#!/usr/bin/env bash
# Install PTP grandmaster: ECHO NTP (chrony) + ptp4l + phc2sys on GM_INTERFACE.
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ETC_PTPLAB=/etc/ptp-lab
DEFAULTS=/etc/default/ptp-gm
CHRONY_ECHO=/etc/chrony/sources.d/echo-ntp.sources

if [[ "$(id -u)" -ne 0 ]]; then
	echo "Run as root: sudo $ROOT/scripts/install-gm.sh" >&2
	exit 1
fi

install -d "$ETC_PTPLAB/gm" "$ETC_PTPLAB/slave"
install -m 0644 "$ROOT/configs/gm/"*.conf "$ROOT/configs/gm/"*.example "$ETC_PTPLAB/gm/" 2>/dev/null || true
install -m 0644 "$ROOT/configs/slave/"*.conf "$ETC_PTPLAB/slave/" 2>/dev/null || true

if [[ ! -f $DEFAULTS ]]; then
	install -m 0644 "$ROOT/configs/gm/env.example" "$DEFAULTS"
	echo "Created $DEFAULTS — set ECHO_NTP_SERVER to your real ECHO NTP host."
fi
# shellcheck source=/dev/null
source "$DEFAULTS"

GM_INTERFACE="${GM_INTERFACE:-enp0s31f6}"
ECHO_NTP_SERVER="${ECHO_NTP_SERVER:-}"

export GM_INTERFACE
if ! "$ROOT/scripts/validate-gm-interface.sh" "$GM_INTERFACE"; then
	RC=$?
	if [[ $RC -eq 2 ]]; then
		echo "Install aborted: GM interface cannot run ptp4l." >&2
		exit 2
	fi
	exit "$RC"
fi

TS_OUT="$(ethtool -T "$GM_INTERFACE")"
USE_HW=0
echo "$TS_OUT" | grep -q 'hardware-transmit' && USE_HW=1

if [[ -z "${PTP_TIME_STAMPING:-}" ]]; then
	[[ $USE_HW -eq 1 ]] && PTP_TIME_STAMPING=hardware || PTP_TIME_STAMPING=software
fi

if [[ $PTP_TIME_STAMPING == hardware ]]; then
	install -m 0644 "$ROOT/configs/gm/ptp4l.conf" "$ETC_PTPLAB/gm/ptp4l.conf"
	PTP4L_CFG="$ETC_PTPLAB/gm/ptp4l.conf"
else
	install -m 0644 "$ROOT/configs/gm/ptp4l-software.conf" "$ETC_PTPLAB/gm/ptp4l.conf"
	PTP4L_CFG="$ETC_PTPLAB/gm/ptp4l.conf"
fi

USE_PHC2SYS="${PTP_USE_PHC2SYS:-auto}"
if [[ $USE_PHC2SYS == auto ]]; then
	[[ $PTP_TIME_STAMPING == hardware ]] && echo "$TS_OUT" | grep -qE 'PTP Hardware Clock: [0-9]+' && USE_PHC2SYS=1 || USE_PHC2SYS=0
fi

# Chrony ECHO source
if [[ -n $ECHO_NTP_SERVER && $ECHO_NTP_SERVER != echo.example.com ]]; then
	cat >"$CHRONY_ECHO" <<EOF
# ECHO time — installed by ptp-lab install-gm.sh
server $ECHO_NTP_SERVER iburst
maxdistance 1.0
minsources 1
EOF
	chmod 0644 "$CHRONY_ECHO"
	# Prefer ECHO over default pools when using dedicated lab GM
	if [[ -f /etc/chrony/chrony.conf ]] && ! grep -q 'pool.ntp.org' /etc/chrony/chrony.conf 2>/dev/null; then
		:
	fi
	systemctl try-reload-or-restart chrony || systemctl restart chrony
	echo "Chrony ECHO source: $CHRONY_ECHO -> $ECHO_NTP_SERVER"
else
	echo "WARN: ECHO_NTP_SERVER unset or still placeholder in $DEFAULTS"
	echo "      Edit $DEFAULTS then re-run: sudo $ROOT/scripts/install-gm.sh"
	rm -f "$CHRONY_ECHO" 2>/dev/null || true
fi

# systemd
install -m 0644 "$ROOT/systemd/ptp-gm.service" /etc/systemd/system/ptp-gm.service
if [[ $USE_PHC2SYS == 1 ]]; then
	install -m 0644 "$ROOT/systemd/ptp-phc2sys.service" /etc/systemd/system/ptp-phc2sys.service
	systemctl enable ptp-phc2sys.service
else
	systemctl disable --now ptp-phc2sys.service 2>/dev/null || true
	rm -f /etc/systemd/system/ptp-phc2sys.service
fi

# Inject interface into unit via drop-in
install -d /etc/systemd/system/ptp-gm.service.d
cat >/etc/systemd/system/ptp-gm.service.d/override.conf <<EOF
[Service]
Environment=GM_INTERFACE=$GM_INTERFACE
ExecStart=
ExecStart=/usr/sbin/ptp4l -f $PTP4L_CFG -i $GM_INTERFACE -m
EOF

if [[ $USE_PHC2SYS == 1 ]]; then
	install -d /etc/systemd/system/ptp-phc2sys.service.d
	cat >/etc/systemd/system/ptp-phc2sys.service.d/override.conf <<EOF
[Service]
Environment=GM_INTERFACE=$GM_INTERFACE
ExecStart=
ExecStart=/usr/sbin/phc2sys -s CLOCK_REALTIME -c $GM_INTERFACE -w -m
EOF
fi

systemctl daemon-reload
systemctl enable ptp-gm.service
systemctl restart ptp-gm.service
[[ $USE_PHC2SYS == 1 ]] && systemctl restart ptp-phc2sys.service

echo ""
echo "Installed under $ETC_PTPLAB"
echo "  GM interface:     $GM_INTERFACE"
echo "  ptp4l config:     $PTP4L_CFG ($PTP_TIME_STAMPING)"
echo "  phc2sys:          $USE_PHC2SYS"
echo "  Defaults:         $DEFAULTS"
systemctl --no-pager status ptp-gm.service || true
[[ $USE_PHC2SYS == 1 ]] && systemctl --no-pager status ptp-phc2sys.service || true

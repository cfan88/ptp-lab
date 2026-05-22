#!/usr/bin/env bash
set -euo pipefail
# shellcheck source=/dev/null
[[ -f /etc/default/ptp-gm ]] && source /etc/default/ptp-gm
IFACE="${GM_INTERFACE:-enp0s31f6}"

echo "=== chrony tracking ==="
chronyc tracking 2>/dev/null || true
echo ""
echo "=== chrony sources ==="
chronyc sources -v 2>/dev/null || true
echo ""
echo "=== interface $IFACE ==="
ethtool -T "$IFACE" 2>/dev/null || true
echo ""
echo "=== ptp4l / phc2sys ==="
systemctl is-active ptp-gm ptp-phc2sys chrony 2>/dev/null || true
if command -v pmc &>/dev/null; then
	pmc -u -b 0 'GET TIME_STATUS_NP' 2>/dev/null || true
fi

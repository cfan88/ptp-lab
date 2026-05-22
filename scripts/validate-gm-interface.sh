#!/usr/bin/env bash
# Validate that GM_INTERFACE supports linuxptp timestamping.
set -euo pipefail

IFACE="${1:-${GM_INTERFACE:-enp0s31f6}}"

if ! ip link show "$IFACE" &>/dev/null; then
	echo "ERROR: interface $IFACE not found" >&2
	exit 1
fi

if ! command -v ethtool &>/dev/null; then
	echo "ERROR: ethtool not installed" >&2
	exit 1
fi

OUT="$(ethtool -T "$IFACE" 2>&1)" || {
	echo "ERROR: ethtool -T $IFACE failed" >&2
	exit 1
}

echo "=== $IFACE ==="
echo "$OUT"

HAS_HW=0
HAS_SW_TX=0
HAS_PHC=0
echo "$OUT" | grep -q 'hardware-transmit' && HAS_HW=1
echo "$OUT" | grep -q 'software-transmit' && HAS_SW_TX=1
echo "$OUT" | grep -qE 'PTP Hardware Clock: [0-9]+' && HAS_PHC=1

if [[ $HAS_HW -eq 1 ]]; then
	echo "OK: hardware PTP supported (recommended GM path + phc2sys)"
	exit 0
fi

if [[ $HAS_SW_TX -eq 1 ]]; then
	echo "OK: software-transmit supported (software ptp4l only; no phc2sys)"
	exit 0
fi

echo "ERROR: $IFACE lacks hardware-transmit and software-transmit — ptp4l cannot run" >&2
echo "       USB adapter enxa0cec882e6b1 (r8152) is in this category on this host." >&2
echo "       Use built-in enp0s31f6 for the slave Ethernet segment." >&2
exit 2

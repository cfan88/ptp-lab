#!/usr/bin/env bash
set -euo pipefail
IFACE="${1:-enp0s31f6}"
OUT="${2:-/home/chen/work/ptp-lab/logs/ptp-$(date +%Y%m%d-%H%M%S).pcap}"
mkdir -p "$(dirname "$OUT")"
exec sudo tcpdump -i "$IFACE" -w "$OUT" 'udp port 319 or udp port 320'

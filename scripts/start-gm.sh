#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
if [[ "$(id -u)" -ne 0 ]]; then
	exec sudo "$ROOT/scripts/start-gm.sh" "$@"
fi
# shellcheck source=/dev/null
[[ -f /etc/default/ptp-gm ]] && source /etc/default/ptp-gm
systemctl start chrony
systemctl start ptp-gm
systemctl start ptp-phc2sys 2>/dev/null || true
systemctl --no-pager status ptp-gm ptp-phc2sys chrony 2>/dev/null | head -40

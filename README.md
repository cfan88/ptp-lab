# PTP Lab — Ubuntu Grandmaster

Precision Time Protocol lab on Ubuntu using **linuxptp** + **chrony**. The GM syncs system time from **ECHO** (NTP), then distributes time to PTP slaves.

## Recommended interface

| Interface | Role | PTP |
|-----------|------|-----|
| **enp0s31f6** | **GM (use this)** | Hardware + PHC 0 |
| enxa0cec882e6b1 | Not for PTP | No TX timestamping (r8152 USB) |

Connect slaves to the **built-in Ethernet** port (`enp0s31f6`), not the USB adapter.

## Quick start

1. Set your ECHO NTP server in `configs/gm/env.example` or after install in `/etc/default/ptp-gm`:

   ```bash
   ECHO_NTP_SERVER=your.echo.ntp.host
   GM_INTERFACE=enp0s31f6
   ```

2. Install (requires root):

   ```bash
   chmod +x scripts/*.sh
   sudo ./scripts/install-gm.sh
   ```

3. Verify:

   ```bash
   ./scripts/check-timestamps.sh
   ./scripts/validate-gm-interface.sh enp0s31f6
   ```

## Installed paths

| Path | Purpose |
|------|---------|
| `/etc/ptp-lab/gm/` | `ptp4l` configs |
| `/etc/default/ptp-gm` | `ECHO_NTP_SERVER`, `GM_INTERFACE` |
| `/etc/chrony/sources.d/echo-ntp.sources` | ECHO NTP (when server configured) |
| `/etc/systemd/system/ptp-gm.service` | Grandmaster |
| `/etc/systemd/system/ptp-phc2sys.service` | PHC ← system clock |

## Manual start

```bash
sudo ./scripts/start-gm.sh
```

## Slave stubs

`configs/slave/` and `systemd/ptp-slave.service` are placeholders for a separate slave host.

## Docs

- [hardware.md](docs/hardware.md) — NIC comparison
- [topology.md](docs/topology.md) — lab diagram
- [troubleshooting.md](docs/troubleshooting.md)

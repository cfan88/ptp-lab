# Troubleshooting

## ptp4l fails on USB interface

Symptom: `does not support requested timestamping mode` on `enxa0cec882e6b1`.

Fix: Set `GM_INTERFACE=enp0s31f6` in `/etc/default/ptp-gm`, cable slaves to built-in port, re-run install.

## `enp0s31f6` shows NO-CARRIER

`ptp4l` may start but slaves need a link. Connect cable; `ip link set enp0s31f6 up`.

## Chrony not using ECHO

Check `/etc/default/ptp-gm` — `ECHO_NTP_SERVER` must not be `echo.example.com`.

```bash
sudo nano /etc/default/ptp-gm
sudo /home/chen/work/ptp-lab/scripts/install-gm.sh
chronyc sources -v
```

## Check services

```bash
./scripts/check-timestamps.sh
sudo systemctl status ptp-gm ptp-phc2sys chrony
sudo journalctl -u ptp-gm -u ptp-phc2sys -n 50
```

## Validate interface before install

```bash
./scripts/validate-gm-interface.sh enp0s31f6
./scripts/validate-gm-interface.sh enxa0cec882e6b1   # expect exit 2
```

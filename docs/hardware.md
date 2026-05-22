# Hardware — PTP interfaces on this host

## Recommended GM: `enp0s31f6` (built-in Ethernet)

| Property | Value |
|----------|--------|
| Driver | Intel (onboard) |
| PTP | Hardware TX/RX timestamping |
| PHC | `/dev/ptp0` (index 0) |
| linuxptp | `ptp4l` (hardware) + `phc2sys` |

**Wiring:** Connect the PTP slave switch or devices to the **built-in RJ45** (`enp0s31f6`), not the USB adapter. Link must be up (`NO-CARRIER` means no cable).

Verify:

```bash
ethtool -T enp0s31f6
./scripts/validate-gm-interface.sh enp0s31f6
```

## Not suitable for PTP GM: `enxa0cec882e6b1` (USB Realtek RTL8153)

| Property | Value |
|----------|--------|
| Driver | `r8152` |
| PTP | Receive-only software stamping |
| PHC | None |
| linuxptp | **Fails** — no `software-transmit` |

`ethtool -T` shows only `software-receive`. `ptp4l` reports:

`interface 'enxa0cec882e6b1' does not support requested timestamping mode`

Use this port for general networking if needed; do **not** use it as the PTP GM port on this PC.

## Time chain (GM)

1. **ECHO NTP** → `chrony` disciplines `CLOCK_REALTIME`
2. **`phc2sys`** → PHC on `enp0s31f6` follows system clock
3. **`ptp4l`** → Grandmaster announces/sync on `enp0s31f6` using PHC

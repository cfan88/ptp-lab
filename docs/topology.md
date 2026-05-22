# Topology

```
                    [ ECHO NTP server ]
                            |
                      (NTP, chrony)
                            |
                    [ This Ubuntu PC ]
                     CLOCK_REALTIME
                            |
                      phc2sys -w
                            |
                     PHC (enp0s31f6)
                            |
                      ptp4l GM
                            |
              ===== Ethernet (built-in) =====
                     |            |
               [ PTP slave ]  [ PTP slave ]
```

- **GM port:** `enp0s31f6` — slave network on built-in Ethernet.
- **Not GM:** `enxa0cec882e6b1` — USB adapter; no PTP TX on this host.
- **Domain:** 0 (default in `configs/gm/ptp4l.conf`).

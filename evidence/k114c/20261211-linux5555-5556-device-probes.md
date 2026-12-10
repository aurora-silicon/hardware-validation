# Linux #5555 and #5556 device probes on K114c

- **Linux #5555 at `82103f97be24d1d5cbcf303c7184bed0fdf7119d`.** The contributor built both K114c and K116c DTBs. On the K114c boot, the PMP driver bound and the controller reported the bandwidth voter present. GPU-load voting and a K116c hardware run remain open. [PMP report](https://github.com/aurora-silicon/linux/pull/5555)
- **Linux #5556 at `6d8c3e52e61c5a4a59c547333f7b67337f768c6d`.** The contributor reports that the ANE driver accepted the loader handoff on K114c and created `/dev/accel/accel0`. This result covers device enumeration. A submitted accelerator job on the tested firmware remains open. [ANE report](https://github.com/aurora-silicon/linux/pull/5556)

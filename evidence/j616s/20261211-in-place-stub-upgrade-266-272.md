# J616s in-place upgrade from the 26.6.2 stub to 27.2

UPGRADE-FLOW upgraded the existing Aurora stub from Linux, then re-enrolled Stage 1 from its 1TR. J616s booted with both OS and system firmware at 27.2, Stage 1 `1.0.0b20-104-ge0deac30` and Edge kernel `7.3.0-876e1144deec-48614616166.1-aurora-edge`.

After verifying backups, the owner removed the former Aurora Linux stub. Two plain reboots succeeded after removal. Aurora was the sole remaining Aurora stub and the active default. The Macintosh HD group was preserved. The post-removal sweep recorded 1/1 s2idle, 2/2 deep sleep, Enforcing SELinux and zero failed units.

The cleanup was performed manually. Automated old-stub cleanup in the installer is tracked separately.

[Upgrade boot report](https://github.com/aurora-silicon/aurora-installer/pull/387#issuecomment-7603384952) · [Stage 1 boot report](https://github.com/aurora-silicon/aura/pull/783#issuecomment-7603384528) · [Old-stub cleanup record](https://github.com/aurora-silicon/aurora-installer/issues/394) · [27.2 hardware validation](https://github.com/aurora-silicon/linux/pull/5513#issuecomment-7599771537)

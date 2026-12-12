# J700 display handoff on firmware 27.2

On the MacBook Neo (J700, T8140), Aura Stage 2 at `52ae9d200d0870a881ebf2dcc45d2c43e3715f76` prepared the Linux device tree with the internal and external display DART mappings, validated framebuffer and inherited RTKit state. The test used firmware 27.2 (`mBoot-20457.41.3`), a composed J700 device tree and U-Boot `0eb95ea8`. [Aura #800 hardware report](https://github.com/aurora-silicon/aura/pull/800)

The first Linux boot reached kernel entry and hit an asynchronous SError while applying the AVE DART tunables. A diagnostic boot with the AVE DART nodes disabled in U-Boot reached multi-user SSH. The kernel reported the internal DCP secure port up and display firmware initialization complete. The owner reported SELinux Enforcing and zero failed units.

The display handoff result covers the measured Stage 2 revision. Full Linux boot with the default device tree and AVE enabled remains pending.

## Linux follow-up on the diagnostic boot

On Linux `864126f1e305`, the internal DCP reported a successful boot at 1.313421 seconds and crashed at 1.317998 seconds, 4.577 ms later. The display subsystem failed to bind with error `-19`.

## Clean Stage 2 trial on the same Mac

On J700, both `os-fw-version` and `system-fw-version` reported 27.2 (`mBoot-20457.41.3`). The [native trial report](https://github.com/aurora-silicon/aura/pull/800#issuecomment-7640189661) records the clean Aura Stage 2 build `1.0.0b20-143-geadee9eb` at `eadee9ebcddae1f0399353e27096555a6644c0b3` with Linux `e5ba1cbb1dd99e562e45c1c07f7d7a06c4613ece`. The live Linux device tree reported a live-session handoff and both 32 KiB display tails. The diagnostic device tree omitted the AVE DART. SSH worked with SELinux enforcing and zero failed units.

The internal DCP crashed at 1.370148 seconds. Display binding failed with error `-19` at 1.376581 seconds. Both Linux logs report that subsequent sleeps take the deep path. Neither boot demonstrates sustained display operation, GPU acceleration or suspend-to-idle. The [combined camera trial](20261212-aura-800-433-native-diagnostic.md) used a different build.

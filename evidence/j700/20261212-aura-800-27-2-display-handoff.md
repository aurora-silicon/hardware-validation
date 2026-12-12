# J700 display handoff on firmware 27.2

On the MacBook Neo (J700, T8140), Aura Stage 2 at `52ae9d200d0870a881ebf2dcc45d2c43e3715f76` prepared the Linux device tree with the internal and external display DART mappings, validated framebuffer and inherited RTKit state. The test used firmware 27.2 (`mBoot-20457.41.3`), a composed J700 device tree and U-Boot `0eb95ea8`. [Aura #800 hardware report](https://github.com/aurora-silicon/aura/pull/800)

The first Linux boot reached kernel entry and hit an asynchronous SError while applying the AVE DART tunables. A diagnostic boot with the AVE DART nodes disabled in U-Boot reached multi-user SSH. The kernel reported the internal DCP secure port up and display firmware initialization complete. The owner reported SELinux Enforcing and zero failed units.

The display handoff result covers the measured Stage 2 revision. Full Linux boot with the default device tree and AVE enabled remains pending.

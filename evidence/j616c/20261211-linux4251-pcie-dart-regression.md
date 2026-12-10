# J616c boot and PCIe regression control for Linux #4251

The operator booted a J616c (M4 Max, T6041) on firmware 27.2 with the stacked kernel `7.3.0-j616c-272-peer4071+`, carrying Linux #4071, #4251 at `ca93ce1642870328a67434c60e2f697244689ae9` and #2371 on main `733b166ead9a`.

Built-in PCIe endpoints and all five DCP PIODMA instances probed successfully. The operator reported working Wi-Fi, Bluetooth and SDHC and zero DART errors or faults. The machine had no tunnel endpoint attached, so this boot covers the on-board regression control.

[J616c operator report](https://github.com/aurora-silicon/linux/pull/4251#issuecomment-7583929313)

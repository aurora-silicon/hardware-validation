# J616s firmware 27.2 in-place upgrade boot

The operator booted J616s (M4 Pro, T6040) from the stub upgraded in place from firmware 26.6.2 to 27.2. The reported Stage 1 build was `1.0.0b20-104-ge0deac30` from exact Aura #783 head `e0deac3047cbf92ae3cf6fecee0e992cd3887dae`. It includes the `ca25fefb` Stage 1 revision pinned by Installer #387. Both receipts describe the same boot.

The boot used EDGE `7.3.0-876e1144deec` with SELinux Enforcing and zero failed units. It passed 1/1 s2idle and 2/2 deep-sleep cycles. The operator reported that the display, GPU, camera, microphone, Bluetooth and SEP matched an earlier 27.2 sweep. The early-IRQ failure was outside the reproduced cases, and the run used the combined Stage 1 build.

[Aura #783 exact Stage 1 boot](https://github.com/aurora-silicon/aura/pull/783#issuecomment-7603384528) · [Installer #387 combined upgrade boot](https://github.com/aurora-silicon/aurora-installer/pull/387#issuecomment-7603384952)

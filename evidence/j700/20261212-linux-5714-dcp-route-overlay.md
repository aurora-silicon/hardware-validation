# Linux #5714 DCP route validation on J700

## Earlier module overlay

The author tested the `appledrm.ko` change from `f7e9c71ae7725918d52ed0244358c8c5f2c8d884` in a one-shot initramfs overlay on J700. The saved kernel was `7.3.0-864126f1e305-48356847381.1-aurora-edge`. The reported OS firmware was 26.6.2 and system firmware was 27.2. The loaded test module had build ID `722e6b1fa0c3a1736d5fa9cc4534a824a3585f11`.

Both expected DCP devices bound. Type-C ports 0 and 1 and the port 0 partner enumerated. The internal panel stayed enabled with seven modes around two s2idle cycles and one deep sleep. The author reported zero DCP crashes, flip/swap timeouts, kernel oops or failed units, and verified restoration of the saved kernel and stock module. Native OS firmware 27.2 remains a separate qualification. [Author validation](https://github.com/aurora-silicon/linux/pull/5714)

## Full kernel and device tree on 26.6.2

[DjDeveloperr’s separate J700 trial](https://github.com/aurora-silicon/linux/pull/5714#issuecomment-7641646374) used the kernel, modules and DTB built from `f7e9c71ae7725918d52ed0244358c8c5f2c8d884`. All 125 loaded modules matched the kit. Boot `377478d4-29d7-4a27-b38d-33e41893284c` used packaged Aura Stage 2 `gfaaeed17` and Mesa `051f62eeece5`.

| Component | Measured identifier |
| --- | --- |
| Kernel build ID | `25178e2da253acd16c47aa95116646673b21ce0b` |
| appledrm build ID | `5bad02893ab8eb40b920c1a5b1e753e52f18e351` |
| DTB SHA-256 | `36af2684e53afe0cf347ac029ae5ed878ae2df91c115734d3b0173980fa62f16` |

Both DCPs bound to appledrm and both Type-C controllers enumerated with partners. The internal panel stayed at 2408 × 1506 across deep sleep. Wayland vkcube presented 120 frames before sleep and 120 after wake. KWin kept the same process ID. The external route stayed enabled with no external monitor attached.

The RTC0 command succeeded. Linux and firmware each recorded one successful resume with zero failed suspends. The tester measured 19.895 seconds asleep for a 20-second alarm using the difference between BOOTTIME and MONOTONIC. Journal receipts placed both power management events inside the command interval despite a roughly 238 ms offset in the kernel timestamps. The tester reported no new display or kernel errors and no failed units.

The [display KUnit job](https://github.com/aurora-silicon/linux/actions/runs/48876079514/job/150330267292) covered refusal on 27.2. The hardware result covers the supported 26.6.2 path only.

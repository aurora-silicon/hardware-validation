# J473 AOP probe history for the Mac mini device tree

Two earlier J473 (M2 Mac mini) trials used the saved fleet89 kernel with a replacement firmware-27 device tree. The kernel journal distinguishes the AOP result from the USB and sleep checks.

| Linux revision | Device tree | AOP result |
| --- | --- | --- |
| [7ac40a3e978a](https://github.com/aurora-silicon/linux/pull/3515#issuecomment-7240247867) | Processor enabled | Failed. Endpoint discovery and probe returned −62, and RTKit wake timed out. |
| [cbb4c430d9fd](https://github.com/aurora-silicon/linux/pull/3515#issuecomment-7240771034) | Processor, mailbox, DART and audio DMA controller disabled | No AOP probe errors in the saved, trial or restored boot. The processor was disabled throughout the trial. |

The [initial smoke result](https://github.com/aurora-silicon/linux/pull/3515#issuecomment-7240246430) at 7ac40a3e978a covered USB4 and s2idle. The full journal subsequently showed three AOP errors on that boot. Both trials passed the two USB4 tunnel checks and one short RTC s2idle cycle each. The operator restored fleet89 after the trials.

[Linux #5825](https://github.com/aurora-silicon/linux/pull/5825) now describes the hardware while disabling the absent laptop services and adds a driver check before starting the processor. The earlier trials provide background only. A boot with the matching new kernel and device tree is still required to assess that behavior.

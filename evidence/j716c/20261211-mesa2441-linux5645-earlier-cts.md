# Earlier J716c Vulkan tests for Mesa #2441 and Linux #5645

The author of Mesa #2441 reports that an earlier J716c M5 Max run of the same compiler patch passed 1,206 Vulkan CTS cases with zero differences and zero GPU faults. The report gives no measured revision for that earlier run. The current stacked head `b01d7f5ef9ee1978ea352cf9d819540a619c4c0a` passed host tests and a Borealis cross-build. Its exact native run was queued when the PR opened. [Mesa author report](https://github.com/aurora-silicon/mesa/pull/2441)

The author of Linux #5645 reports that an earlier J716c M5 Max trial of the same attachment-ordering patch booted with zero failed units or GPU faults and passed 1,206 Vulkan CTS cases. The report gives no measured revision for that earlier trial. At current head `8c3b83b12d1ce6d9f538fca0bf75af8ff53103cf`, the author reports 852 arm64 KUnit passes and one skip, with the exact native trial queued. [Linux author report](https://github.com/aurora-silicon/linux/pull/5645)

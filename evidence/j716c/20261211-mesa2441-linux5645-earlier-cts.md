# Earlier J716c Vulkan tests for Mesa #2441 and Linux #5645

The author of Mesa #2441 reports that an earlier J716c M5 Max run of the same compiler patch passed 1,206 Vulkan CTS cases with zero differences and zero GPU faults. The report gives no measured revision for that earlier run. The current stacked head `b01d7f5ef9ee1978ea352cf9d819540a619c4c0a` passed host tests and a Borealis cross-build. Its exact native run was queued when the PR opened. [Mesa author report](https://github.com/aurora-silicon/mesa/pull/2441)

The author of Linux #5645 reports that an earlier J716c M5 Max trial of the same attachment-ordering patch booted with zero failed units or GPU faults and passed 1,206 Vulkan CTS cases. The report gives no measured revision for that earlier trial. At current head `8c3b83b12d1ce6d9f538fca0bf75af8ff53103cf`, the author reports 852 arm64 KUnit passes and one skip, with the exact native trial queued. [Linux author report](https://github.com/aurora-silicon/linux/pull/5645)

## Exact J716c results

The author subsequently ran Mesa `b01d7f5ef9ee1978ea352cf9d819540a619c4c0a` on J716c. The candidate and system Vulkan drivers gave the same outcomes in all 806 selected cases, with 534 passes, 272 unsupported, zero failures, crashes or device losses, and no GPU errors in the kernel log. The candidate library hash begins `7e39b478edcb`. The comparison covered selection, subgroup arithmetic, render passes and storage buffers. [Exact Mesa evidence](https://github.com/aurora-silicon/mesa/pull/2441)

The author also ran Linux `8c3b83b12d1ce6d9f538fca0bf75af8ff53103cf` on J716c. It booted to Hyprland with zero failed units or GPU errors. The reported 806-case CTS selection produced 534 passes, 272 unsupported and zero failures. [Exact Linux evidence](https://github.com/aurora-silicon/linux/pull/5645)

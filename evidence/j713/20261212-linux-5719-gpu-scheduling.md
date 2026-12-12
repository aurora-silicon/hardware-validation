# J713 GPU scheduling and resume on Linux #5719

On 2026-12-12 the M4 MacBook Air, T8132, G16G B0 passed all 122 GPU soak checks on [Linux 2542fe4235e19c7ad0fc47039d6cd838288b2e04](https://github.com/aurora-silicon/linux/commit/2542fe4235e19c7ad0fc47039d6cd838288b2e04). Both kernels produced correct readbacks in all five paired trials. The candidate completed fewer renders and more long compute jobs per run.

## Paired workload

Each kernel ran a five-second warm-up followed by five 20-second runs of the [#5604](https://github.com/aurora-silicon/linux/issues/5604) mixed workload (render mix, depth 2, 1 ms). The table gives the median and range across those five runs. The wait column summarizes each run’s maximum.

| Kernel | Render completions | Long compute completions | Maximum render wait (ms) |
| --- | ---: | ---: | ---: |
| Saved `3ab95c81a636` | 133,086 (131,528–133,723) | 37,222 (36,659–37,439) | 25.4 (25.0–25.6) |
| Trial `2542fe4235e1` | 91,764 (90,997–92,062) | 45,998 (45,121–47,264) | 25.6 (25.3–27.7) |

Median render completions changed by -31.0% and median long compute completions by +23.6%. The saved kernel differs from the patch’s parent `f85a5e02aa09`, so these measurements cannot isolate the contribution of the patch. Neither kernel reproduced the reported readback error on this Mac. Both also passed the stock `compute.long` and `queue.depth` controls. No trial reported device loss or a kernel fault.

## Separate soak and resume boot

The trial completed eight loops with 64 Vulkan checks, 48 OpenGL checks and ten additional short-lived Vulkan clients. All 122 result records reported success, with no invalid results or kernel GPU errors. The Mac resumed from suspend-to-idle on the RTC alarm and passed the post-wake Vulkan render test. This run did not exercise deep sleep. The wake log recorded zero kernel errors.

The [lab report](https://github.com/aurora-silicon/linux/pull/5719#issuecomment-7644684806) identifies the default command line and matching device tree. The [cloud build](https://github.com/aurora-silicon/cloud-build/actions/runs/48917307180) produced kernel `7.3.0+`. The staged kernel SHA-256 was `cc65719562dd72dfec72db7d94cd96da75794d8d17a49d48d233c5a6995e064f`. Both test sequences ended back on the saved kernel with SELinux enforcing and zero failed units. The installed Stage 2 version was `dev-b93a92cf49ae`.

[Companion measurements on J615](../j615/20261212-linux-5719-gpu-scheduling.md)

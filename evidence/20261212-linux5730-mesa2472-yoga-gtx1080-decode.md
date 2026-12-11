# Linux #5730 and Mesa #2472 Pascal decode on a Yoga with GTX 1080

The contributor used a Lenovo Yoga x86-64 (Arch 7.3.6) and a GTX 1080 GP104 eGPU. Exact Nouveau `c790e5043c14a8d8f278de914eb557d28feae7e6` with the default PMU setting did not expose the new decode object. Module load and unload completed with no faults or oopses. In the opt-in arm, the contributor paired that kernel module with exact Mesa NVK `2f0fcba7470aea529206ce9753224e8edd7cfd85`. The stack exposed H.264 and H.265 Vulkan Video support and logged zero GPU faults.

| Workload | Frames matching CPU decode by MD5 |
| --- | ---: |
| H.264 480p High | 30/30 |
| H.264 1080p High with B-frames | 60/60 |
| H.265 480p Main | 30/30 |
| H.265 1080p Main with B-frames | 60/60 |
| H.265 2160p Main | 15/15 |

Both PRs describe the same 195-frame run. An ARM64 Mac eGPU run and other NVIDIA devices remain unverified on hardware. [Exact kernel results](https://github.com/aurora-silicon/linux/pull/5730) · [Exact Mesa results](https://github.com/aurora-silicon/mesa/pull/2472)

## Revised Mesa #2472

The updated PR reports a repeat at exact Mesa `2a8fcb6d3b1f1e920dc6533bd6aa6ddf909d34bb` against the same Nouveau `c790e5043c14a8d8f278de914eb557d28feae7e6` on the Yoga and GTX 1080. All 195 H.264 and H.265 decoded frames again matched CPU decode by MD5, with zero GPU faults reported. ARM64 Mac eGPU validation remains pending. [Revised Mesa test report](https://github.com/aurora-silicon/mesa/pull/2472)

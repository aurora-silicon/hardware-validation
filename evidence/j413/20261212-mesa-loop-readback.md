# Borealis counted-loop readback on M2

J413, G14G B0, 12 December 2026. Fedora 45, kernel `38bfb6b2bd37`, Aura `dev-b93a92cf49ae`. A direct Vulkan comparison of [parent e692c5ee3eae](https://github.com/aurora-silicon/cloud-build/actions/runs/48921771636) and [merge 4726b8197c24](https://github.com/aurora-silicon/cloud-build/actions/runs/48921771685) used per-process overlays on the same saved boot. The [workload and controls](https://github.com/aurora-silicon/hardware-validation/blob/b3cfe9bef11ea628b1611e4cd055b6659ccf8d99/evidence/j713/20261212-mesa-guards-stores.md) match the M4 Air check for [Mesa 1543](https://github.com/aurora-silicon/mesa/issues/1543). This run checked output after a single dispatch in each fresh process.

| Shader | Parent stores | Merge stores | Parent instructions | Merge instructions |
|---|---:|---:|---:|---:|
| Runtime loop | 15 | 5 | 97 | 65 |
| Mixed order | 2 | 2 | 23 | 23 |
| Straight line | 2 | 2 | 19 | 19 |
| Mutable read | 4 | 4 | 46 | 46 |

All eight processes matched 524,288 reference results and preserved all 524,288 padding words. The loop used 35 then 31 registers. Both versions retained 1,024 threads with zero scratch. The table counts static stores after register allocation.

An earlier timing probe stopped before it produced samples. The direct run recorded the individual queries. All eight timestamp pairs had equal start and end values, including 503142576041 twice on the parent loop and 504053144625 twice on the merge loop. There is no usable GPU timing comparison for this run.

The temporary files were removed, the saved default and boot ID were unchanged, the next boot entry was empty, SELinux remained enforcing and zero units failed. No new kernel GPU errors or denials appeared.

[Prior board receipt](https://github.com/aurora-silicon/mesa/pull/2126#issuecomment-7644042502) · [Previous GPU notes](https://github.com/aurora-silicon/hardware-validation/blob/568adefa7d53769fa474a3b12f63a7ebd2167371/status/j413.yml)

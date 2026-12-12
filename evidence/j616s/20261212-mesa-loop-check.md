# M4 Pro store coalescing in a counted loop

J616s, G16S B1, 12 December 2026. Fedora 45, kernel `876e1144deec`, Aura `dev-b93a92cf49ae`. This repeats the [M4 Air experiment](https://github.com/aurora-silicon/hardware-validation/blob/b3cfe9bef11ea628b1611e4cd055b6659ccf8d99/evidence/j713/20261212-mesa-guards-stores.md) for [Mesa 1543](https://github.com/aurora-silicon/mesa/issues/1543) on the M4 Pro. The [parent](https://github.com/aurora-silicon/cloud-build/actions/runs/48921771636) and [merge](https://github.com/aurora-silicon/cloud-build/actions/runs/48921771685) of [PR 1701](https://github.com/aurora-silicon/mesa/pull/1701) ran in isolated Borealis overlays on the same saved boot. This report uses only the direct Vulkan run with the corrected descriptor layout.

The shader loops to a runtime push constant, loading and storing the same element. Its SPIR-V SHA-256 was `3422e1634ab087755d84423ce30e789dc6333a6dc6559ec12df38189284db0c9`. The unrolled loop and tails changed from 15 scalar stores to five stores with widths 4, 4, 4, 2 and 1. The instruction count dropped from 232 to 222. The main binary hashes began `704ac329af28` and `f4cd09630d54`. The preamble and all three control programs (straight-line, mixed order and mutable read) were byte-identical across revisions.

All 40 processes matched 524,288 results and preserved 524,288 padding words each. Eight processes collected diagnostic data. The other 32 ran in eight blocks of parent, merge, merge, parent with four warmups then 20 measured dispatches per process. The GPU returned 64 valid timestamp bits and a 1 ns period.

| Block | Parent e692c5ee3eae median ns | Merge 4726b8197c24 median ns |
|---|---:|---:|
| 1 | 21687.5 | 18416.5 |
| 2 | 21708 | 18292 |
| 3 | 21667 | 18333 |
| 4 | 21708 | 18416.5 |
| 5 | 21645.5 | 18375 |
| 6 | 21625 | 18458 |
| 7 | 21646 | 18292 |
| 8 | 21667 | 18312.5 |
| Pooled | 21667 | 18334 |

GPU time decreased in all eight blocks. The median of the eight paired percentage changes was **−15.28%**. This measures the test shader only. There were no new kernel GPU errors or denials. The test directory was removed, the running and default kernels matched, the next entry was empty and SELinux remained enforcing with zero failed units.

[Prior board receipt](https://github.com/aurora-silicon/mesa/pull/2270) · [Previous GPU notes](https://github.com/aurora-silicon/hardware-validation/blob/5ffdefceff53a55e6a74d3a6bb6d6ce1c90bb6d8/status/j616s.yml)

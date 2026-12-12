# J873g large constant array comparison

The [Mesa #2481 report](https://github.com/aurora-silicon/mesa/pull/2481) covers Mesa `a7918a1af20e95938de0855b60a8af4e81518690` on Mac mini M6 (J873g, G18G B1) with Linux `7.3.0-aurora-j873-ave+`. The assertion build passed five unit tests and all 184 executed Vulkan CTS cases. Four further cases were unsupported. The contributor reported zero GPU faults.

Five interleaved release comparisons against `2bf711763bcf7801f556d102b367c635b9724ad1` used the same Mac with shader caching disabled. Outputs were bit-exact in every workload.

| Shader and lookup table | Base (ms) | Head (ms) |
| --- | ---: | ---: |
| Compute, 512 bytes | 2.910 | 0.642 |
| Vertex, 512 bytes | 116.523 | 0.759 |
| Fragment, 512 bytes | 300.076 | 0.654 |
| Compute, 64 bytes | 0.639 | 0.648 |

The 64-byte compute case took 0.009 ms longer (1.41%). The report provides no per-run spread. The measurements cover G18G only.

## Follow-up at 496bbe4758fd

The [follow-up report](https://github.com/aurora-silicon/mesa/pull/2481#issuecomment-7640813229) covers `496bbe4758fdeed7220fe02c56e0b1e857fc0d4e` on the same J873g and kernel. The assertion test passed with new checks at exactly 32 bytes for compute and 256 bytes for vertex and fragment. The follow-up changed only the test.

The release build ran 262,144 threads with shader caching disabled. Each row summarizes nine interleaved pairs. Times are medians calculated from the published pairs. The last column counts pairs in which the head took less time.

| Compute table | Iterations | Base (ms) | Head (ms) | Faster pairs |
| --- | ---: | ---: | ---: | ---: |
| 32 bytes | 256 | 1.418 | 1.428 | 2/9 |
| 64 bytes | 256 | 2.452 | 0.987 | 9/9 |
| 128 bytes | 256 | 4.515 | 0.987 | 9/9 |
| 256 bytes | 128 | 5.541 | 0.661 | 9/9 |
| 512 bytes | 64 | 490.605 | 0.608 | 9/9 |

The 32-byte control uses the same path in both builds. The heavier 64-byte workload saved 1.431 to 1.505 ms per pair. The original light workload remains a separate measurement. The contributor reported bit-exact results, zero GPU faults and no G13–G17 retest.

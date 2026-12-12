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

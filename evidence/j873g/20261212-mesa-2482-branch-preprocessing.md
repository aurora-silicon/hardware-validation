# J873g branch preprocessing and loop unrolling

The contributor for [Mesa #2482](https://github.com/aurora-silicon/mesa/pull/2482) tested `5ab4a6ac8a64094d06b6e6e58fe1d4eedd9defdc` on a Mac mini M6 (J873g, G18G B1) running Linux `7.3.0-aurora-j873-ave+`. The assertion build passed 2,483 unit tests including 11 branch tests. One oracle test was skipped. The Vulkan run passed 751 executed cases (8 API, 12 synchronization, 80 compute, 27 conditionals and 624 loops). Four additional cases were unsupported. No GPU faults were reported.

Five interleaved release comparisons against `13bce722f94f` used the same machine with shader caching disabled. The contributor reported bit-exact output for every case.

| Workload | Branch taken | Base (ms) | Head (ms) |
| --- | ---: | ---: | ---: |
| Compute particle collision | 0% | 1.498 | 0.803 |
| Compute particle collision | 5% | 1.497 | 0.860 |
| Compute particle collision | 50% | 1.486 | 1.180 |
| Fragment, 32 iterations | 0% | 2.058 | 0.396 |
| Fragment, 32 iterations | 5% | 2.313 | 0.515 |
| Fragment, 32 iterations | 100% | 2.314 | 2.037 |
| Fragment, 64 iterations | 0% | 3.353 | 0.768 |
| Fragment, 64 iterations | 5% | 2.590 | 0.882 |
| Fragment, 64 iterations | 50% | 2.360 | 1.533 |
| Fragment, 64 iterations | 100% | 2.051 | 2.062 |

The fully taken 64-iteration case took 0.54% longer. The fragment controls `f_pbr_4tex` and `f_ssbo_8load` took 2.24% and 0.49% longer respectively. The vertex control `v_skin_sfu` took 4.03% less time. The initial report gives no timing spread. G13–G17 remain untested.

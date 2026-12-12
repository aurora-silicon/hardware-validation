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

## Paired retest

The [follow-up](https://github.com/aurora-silicon/mesa/pull/2482#issuecomment-7641068686) gives nine interleaved pairs per case on the same J873g against `13bce722f94`. The release build had shader caching disabled. Each timing column below is the median of the indicated series. The paired difference is computed for each pair before taking its median.

| Fragment workload | Base (ms) | Head (ms) | Paired difference (ms) | Slower pairs |
| --- | ---: | ---: | ---: | ---: |
| f_pbr_4tex | 0.413 | 0.392 | −0.003 | 3/9 |
| f_ssbo_8load | 1.387 | 1.372 | −0.011 | 2/9 |
| 64 iterations, 100% taken | 1.810 | 1.965 | +0.152 | 8/9 |

The contributor reported identical shader dumps for the first control and matching compiler statistics for the second. Neither initial control slowdown repeated. In the fully taken loop the instruction count rose from 229 to 236 and control-flow drains from zero to two. Median runtime rose 8.56%. All three comparisons produced bit-exact output.

## Narrower G18G change at 210b9d49

The [contributor's isolation run](https://github.com/aurora-silicon/mesa/pull/2482#issuecomment-7642224349) compared nine interleaved release runs per condition on J873g with shader caching disabled. Revision `210b9d499f2794dcac9bb88a06082128e63f4daf` drops pure-ALU branch preservation and retains conditional load sinking and the larger unroll budget. The pure-ALU 64-iteration loop again matched the baseline shader at 229 instructions and zero control-flow drains. At 100% taken the reported paired median difference was zero.

The two loops with a guarded buffer load took less time at 0%, 5% and 50% taken. They took more time at 100%. Each cell shows the reported base and revision medians in milliseconds.

| Fragment workload | 0% taken | 5% taken | 50% taken | 100% taken |
| --- | ---: | ---: | ---: | ---: |
| Pure ALU, 64 iterations | 1.473 → 1.473 | 1.464 → 1.444 | 1.445 → 1.441 | 1.410 → 1.412 |
| Particle, 32 iterations | 1.728 → 0.443 | 1.778 → 0.528 | 1.500 → 1.014 | 1.500 → 1.564 |
| Particle, 64 iterations | 1.413 → 0.534 | 1.407 → 0.587 | 1.435 → 1.035 | 1.406 → 1.503 |

At 100% taken, the particle medians increased by 64 µs (+4.27%) and 97 µs (+6.90%). The report gives no individual pairs for those two conditions. Register counts fell from 87 to 61 and from 77 to 55 respectively. Output remained bit-exact. The assertion build passed 2,485 unit tests with one skip and all 731 supported Vulkan CTS cases. Two compute cases were unsupported. The contributor reported zero GPU faults.

## Load sinking with the branch always taken

The [contributor’s follow-up](https://github.com/aurora-silicon/mesa/pull/2482#issuecomment-7642600125) isolates load sinking at `210b9d499f27`. Each comparison used nine interleaved release pairs with shader caching disabled. All outputs matched bit for bit.

| Particle loop | Change | Base median, ms | Candidate median, ms | Median paired difference, µs | Candidate faster |
| --- | --- | ---: | ---: | ---: | ---: |
| 32 iterations | Unrolling only | 1.502 | 1.500 | −3 | 6/9 |
| 32 iterations | Unrolling and load sinking | 1.502 | 1.559 | +53 | 1/9 |
| 64 iterations | Unrolling only | 1.391 | 1.389 | −2 | 6/9 |
| 64 iterations | Unrolling and load sinking | 1.391 | 1.501 | +110 | 1/9 |

The published pairs show a slowdown on eight of nine runs of each loop when load sinking is enabled. The unrolling-only builds matched baseline shader statistics. With load sinking, the 32-iteration loop grew from 38 to 229 native immediate loads. The 64-iteration loop gained two control-flow drains. These results concern the fully taken path. The earlier gains at lower branch frequencies still apply.

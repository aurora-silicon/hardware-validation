# J716c Mesa #2449 ray-query regression check

The reporter tested J716c (M5 Max, G17C B1) on kernel `7.3.0-daily14+` using isolated Borealis ICD builds at Mesa base `06f9559bbc0c` and exact PR head `16f7470d4801d1e51a6726ead6c54f5d506c05c1`. They verified the loaded driver for each run and kept the installed kernel and desktop Mesa in place.

Both runs passed all 45 empty acceleration-structure compute cases and all 198 inactive ray-query cases. The report records zero differences, failures, device losses, GPU faults or recoveries. [Exact hardware report](https://github.com/aurora-silicon/mesa/pull/2449#issuecomment-7626539310)

# J873g compute uniform DMA

The [Mesa #2487 contributor](https://github.com/aurora-silicon/mesa/pull/2487) compared Borealis `7500ccd8480134f30cdd52f80db447ae4c2c9052` with parent `ea3fab0e761b7ca2371cc338541ff3355be267ab` on an M6 Mac mini (J873g, G18G B1). Release runs alternated builds with shader caching disabled. Results were bit-exact.

| GPU workload | Base median, ms | Candidate median, ms | Median paired change, ms | Candidate wins |
| --- | ---: | ---: | ---: | ---: |
| Float select | 9.388 | 5.538 | −3.850 | 9/9 |
| Branch/select m1 | 2.451 | 1.567 | −0.938 | 9/9 |
| Branch/select m0 | 2.214 | 1.581 | −0.618 | 9/9 |

The table uses the 27 published pairs. The author also reports 9/9 wins for the eight-load SSBO case, from 1.274 to 1.228 ms, with register use falling from 39 to 29.

CPU recording for 500 dispatches with changing push constants on core 7 went from 38.3 to approximately 41 µs with the cache enabled. That adds about 5.4 ns per dispatch. The report gives no paired spread for CPU time. Its uncached 1,264 µs comparison uses a different configuration.

The assertion build at the candidate passed 2,485 compiler tests, 500/500 varying push constant readbacks and 1,004 supported Vulkan CTS cases. The CTS groups covered basic compute pipelines (80), push constants (61), push descriptors (76), scalar uniform buffers (25), robust buffer access (138) and loops (624). The contributor reported zero failures and zero GPU faults.

## Recording time after the cache change

The [contributor’s follow-up](https://github.com/aurora-silicon/mesa/pull/2487#issuecomment-7643070456) gives nine interleaved pairs per comparison on J873g against `ea3fab0e761`. Each run recorded 500 dispatches with changing push constants on core 7. The release builds enabled the compute program cache on both sides and disabled the shader cache.

| Candidate | Base median, µs | Candidate median, µs | Median paired change, µs | Paired range, µs | Candidate wins |
| --- | ---: | ---: | ---: | ---: | ---: |
| Before the change | 37.80 | 42.80 | +5.60 | +3.50 to +11.50 | 0/9 |
| `c4ca05c79882ce7498095be1c68304e1ac9635e0` | 38.60 | 34.10 | −4.30 | −12.40 to −3.70 | 9/9 |

The median paired saving after the change was 8.6 ns per dispatch. The contributor reported 499 fast hits in 500 dispatches. The assertion build at `c4ca05c79882` passed all three chip checks, 9,600 re-encoding cases, 2,485 compiler tests, 500 exact readbacks and 1,004 supported Vulkan CTS cases with no reported GPU faults. These results cover the listed workloads. The earlier GPU timing table covers `7500ccd84801`.

## Recording across two workers

The [follow-up at 302c6133414626784c722bc7d20808f8a57a054a](https://github.com/aurora-silicon/mesa/pull/2487#issuecomment-7643603015) used the same J873g with kernel `7.3.0-aurora-j873-ave+` and shader caching disabled. The first worker recorded pipeline A and exited. The second recorded pipeline B in a separate command buffer, then resumed the first buffer with A. Both pipelines used the same scratch and uniform layout. Each of the assertion and release builds returned the expected results in 32 of 32 rounds.

The contributor reported five passing unit suites, 500 exact assertion-build readbacks and 100 passing supported Vulkan CTS cases across API smoke, synchronization smoke and basic compute pipelines. Four further cases were unsupported. No kernel errors were reported.

Across nine interleaved recording pairs pinned to core 7, the medians for 500 dispatches were 37.50 µs on the baseline and 34.70 µs on the new revision. Eight pairs improved. The median paired saving was 2.60 µs.

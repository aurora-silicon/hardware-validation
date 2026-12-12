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

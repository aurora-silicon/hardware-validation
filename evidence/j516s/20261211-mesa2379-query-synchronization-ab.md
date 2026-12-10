# J516s query and synchronization A/B for Mesa #2379

The operator reported a failed comparison of exact candidate `c94302350a7e381a49ba73f290e0d26cf274aa01` with its parent `6968f3bfcf89` on J516s (M3 Pro, G15S), using stock drm/asahi on Linux `7.3.0-m9305301a4961`. Each arm selected 165,773 query-pool, synchronization, synchronization2 and API smoke cases.

The base recorded 80,051 passes and 40,236 missing results. The candidate recorded 51,421 passes and 85,255 missing results. The operator classified 35,355 status changes as regressions, including query discard cases that moved from pass to resource error. Both arms had zero new GPU fault or recovery lines. The substantial missing coverage in both arms leaves the cause unresolved. The narrower J700 comparison is a separate run.

[J516s operator report](https://github.com/aurora-silicon/mesa/pull/2379#issuecomment-7602706136)

# J516s query and synchronization A/B for Mesa #2379

The operator compared exact candidate `c94302350a7e381a49ba73f290e0d26cf274aa01` with its parent `6968f3bfcf89` on J516s (M3 Pro, G15S), using stock drm/asahi on Linux `7.3.0-m9305301a4961`. Each arm selected 165,773 query-pool, synchronization, synchronization2 and API smoke cases.

The operator invalidated this broad comparison after finding test-harness failures. The base recorded 40,236 missing results and the candidate recorded 85,255. Both arms lost large groups to deqp-vk segmentation faults. Four additional candidate chunks exited immediately and the harness discarded their stderr.

All 20 named cases passed when the operator reran them individually three times on each arm. The operator is preparing a full comparison with stderr captured. The narrower J700 comparison is a separate run.

[J516s operator report and correction](https://github.com/aurora-silicon/mesa/pull/2379#issuecomment-7602706136)

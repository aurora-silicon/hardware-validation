# J773g query, timestamp and timeline comparison for Mesa #2379

J773g G16G compared Mesa `c94302350a7e381a49ba73f290e0d26cf274aa01` against its #2378 base `6968f3bfcf89` on the same kernel. The lab used the Apple GPU ICD with shader caching disabled. Query-pool, timestamp and timeline cases produced the same outcomes on both arms. All 23,114 results were recorded, with 23,094 passes, 20 unsupported and zero failures, refusals, faults or recoveries on each arm.

This result applies to that PR revision and base. The maintainer reported a forward-merge conflict with the newer branch.

[Exact J773g hardware report](https://github.com/aurora-silicon/mesa/pull/2379#issuecomment-7602049207) · [Forward-merge status](https://github.com/aurora-silicon/mesa/pull/2379#issuecomment-7613382997)

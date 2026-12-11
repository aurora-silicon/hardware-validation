# J713 and M1 Pro Mesa #2400 render packing controls

The owner compared exact Mesa `52291dab8c8c34355cad51e2b09142f56dc0a58d` with `1cffecb82c9e` using Fedora 45 release overlays. J713 on `7.3.0-3ab95c81a636` reported 28,133 passes and 5,490 unsupported cases in each arm of the 33,623-case list.

The M1 Pro on `7.3.0-a83e69cc592b` reported 27,978 passes and 5,645 unsupported cases in the same list. Its general 26,595-case list returned 12,192 passes and 14,403 unsupported cases per arm. There were zero differences and zero GPU firmware crashes. The runs did not measure render-packing cost or reproduce the stale-read bug.

[J713 and M1 Pro same-head comparison](https://github.com/aurora-silicon/mesa/pull/2400#issuecomment-7608609273)

# J614s bounded SSBO tests on the first Mesa #2421 revision

The author identifies J614s M4 Pro with G16S as the Mac used for the first revision `033cc163129fbfe39ce90b33da440f0e34e8457e`. The assertion-enabled build passed all 349 Asahi unit tests.

The replacement `ef7e82bab123e25390c2625398c928c4823f33bd` passed 485 hosted Asahi tests with two skips and zero failures, including the revised bounded SSBO tests. Its separate native results are recorded for [J713](../j713/20261211-mesa2421-bounded-ssbo-comparison.md) and [J813](../j813/20261211-mesa2421-bounded-ssbo-comparison.md).

[Author's J614s result](https://github.com/aurora-silicon/mesa/pull/2421) · [Replacement hosted run](https://github.com/aurora-silicon/mesa/actions/runs/48729299361/job/149794423872)

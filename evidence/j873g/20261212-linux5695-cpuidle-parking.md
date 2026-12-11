# J873g Apple cpuidle and cluster parking with Linux #5695

The author tested Linux `2c99cdc2d25a5dff21e7243b49ce436e2ce2e665` on a J873g (T8152) boot without PSCI, using kernel release `7.3.0-aurora-j873-cpuidle+`. The `apple_idle` driver registered on all 12 CPUs, and each CPU recorded nonzero usage of the second WFI state.

Under the schedutil governor, the shared performance/middle-core cluster recorded 454 parks and 441 restores, while the efficiency-core cluster recorded 368 parks and 279 restores. The author reports zero failed parking operations, errors or warnings. The PSCI path and suspend-to-idle tick suspension were exercised in the host replay. [Author measurements](https://github.com/aurora-silicon/linux/pull/5695)

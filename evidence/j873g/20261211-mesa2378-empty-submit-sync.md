# J873g synchronization CTS on Mesa #2378

The contributor reports a standalone J873g (M6, G18G B1) release build at exact Mesa head `6968f3bfcf893d11cdbf8e614a986194561f3ae8`, running on `7.3.0-aurora-j873-avd+`. All 5,772 supported synchronization CTS cases passed and no GPU faults were reported.

The two timeline semaphore suites passed 2,880/2,880 and 2,873/2,873. Synchronization smoke passed its 12 supported cases, and the two basic binary semaphore suites passed their 3 and 4 supported cases. The report lists six unsupported cases across those three groups.

[J873g standalone contributor report](https://github.com/aurora-silicon/mesa/pull/2378#issuecomment-7601763112)

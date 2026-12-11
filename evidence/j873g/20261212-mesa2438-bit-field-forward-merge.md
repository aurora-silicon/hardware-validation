# J873g bit-field CTS after the Mesa #2438 forward merge

The author tested Mesa `bab88fa3575b3e4896f05be4dc2c42fd4fdbb970` on J873g (T8152, G18G B1) with kernel `7.3.0-aurora-j873-ave+`. The Mesa Asahi suite passed 289 of 289 tests. The focused Vulkan CTS bit-field instruction group passed 3,072 of 3,072 cases with zero failures or GPU faults. [Author hardware report](https://github.com/aurora-silicon/mesa/pull/2438#issuecomment-7624316178)

The forward merge incorporates aurora-wip `09ae90972920`. This result covers the smaller focused retest on the integration head. The earlier full 12,288-case comparison belongs to candidate `0d68b20c66c8`.

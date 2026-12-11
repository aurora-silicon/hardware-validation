# Linux #5718 per-queue compute allowance on J873g

The author tested exact Linux `41725f32c596d75c30b0dc046b53f172c611dc4f` on J873g (M6, T8152, G18G B1). The UAPI advertised the compute-timeout feature, and all six queue-creation checks returned the expected default or clamped allowance.

The same progressing compute job was exercised with the default and a 25-second queue allowance. The default arm reached its 10-second host watchdog and recovered. The allowance arm completed in 11.531 seconds with deterministic output and zero GPU faults or watchdog recovery. The exact candidate passed 1,944 selected Vulkan CTS cases with zero failures. [Author validation](https://github.com/aurora-silicon/linux/pull/5718)

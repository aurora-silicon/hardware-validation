# Linux #5652 J714s SMC debugfs baseline

The contributor read the existing kernel's macsmc-hwmon debugfs key listing on J714s. It contained 3,613 keys. The author reported 345 float keys with values and 1,722 without. The integer counts without values were 269 ui16, 263 ui8, 255 ui32, 147 si32, and 68 si16. This record reports counts and contains no individual SMC key values. [Contributor baseline](https://github.com/aurora-silicon/linux/pull/5652)

The Linux #5652 candidate `64d4861af2ff4ce9b2adc8bb2b6e90ea9e5db0bb` has an author host build. The candidate's complete native key read remains pending.

# J873g Mesa #2402 packed-float unpack

The contributor compared Mesa `e74c2fcd1511069dbcedab6443eb8095ea4518b8` with base `5d3b829ac961248898151c8d3c75cddab9dc03f6` on one J873g boot of `7.3.0-aurora-j873-ave+`. Across 58 Vulkan CTS groups and 26,958 cases per arm, passes rose from 25,017 to 25,029, failures fell from 12 to zero and pipeline refusals fell from 24 to zero. Both builds had 1,929 unsupported cases and zero GPU faults. The twelve fixed cases were in vertex input across the three pipeline modes.

[Same-boot operator report](https://github.com/aurora-silicon/mesa/pull/2402#issuecomment-7607309615)

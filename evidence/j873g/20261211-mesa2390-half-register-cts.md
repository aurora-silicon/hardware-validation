# J873g shader storage verification for Mesa #2390

The contributor ran a release build of exact Mesa `775f627426525ddde8b9537895c852092ea0f846` on J873g (M6, G18G B1), using Linux `7.3.0-aurora-j873-avd+` with the Mesa shader cache disabled.

All eight Vulkan API smoke cases and all 3,285 supported graphics and compute shader storage cases passed. The 16-bit graphics group also recorded 120 unsupported cases. The report records zero failures and zero GPU faults. All 288 executed Asahi tests passed, with one skip.

[J873g contributor report](https://github.com/aurora-silicon/mesa/pull/2390#issuecomment-7603750058)

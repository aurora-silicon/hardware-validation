# J813 Mesa #2398 framebuffer attachment control

The operator tested Mesa #2398 at `95916b7a7b616aa1364fadba9010ec7c3dd10864` in a release build with assertions and the shader cache disabled. J813 used kernel `7.3.0-aurora-j813-mlvnr+` and boot `e1c11361-8893-4ba6-b232-1b582ad4b0c6`.

The monolithic framebuffer attachment group passed 50/50 supported cases with zero failures and zero GPU faults.

[Exact-head operator report](https://github.com/aurora-silicon/mesa/pull/2398#issuecomment-7606238411)

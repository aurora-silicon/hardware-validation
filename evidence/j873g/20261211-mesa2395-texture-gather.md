# J873g texture gather verification for Mesa #2395

The contributor compared Mesa base `f878edbbdb37b41a92730bec6925c66ebd39554e` and exact candidate `c182288f787a32f4fdd47f241002287e4e7d4f15` on J873g (M6, T8152, G18G B1), using the Borealis Vulkan ICD on Linux `7.3.0-aurora-j873-avd+`. The Mesa release builds used `-DNDEBUG` and ran with the shader cache disabled.

Texture gather improved from 400 to 762 passes out of 3,174 cases. The 2,412 unsupported cases were unchanged. The candidate cleared all 166 runtime-offset result mismatches and all 196 constant-offset pipeline failures.

The candidate also passed 8 API smoke, 615 texture-query and fetch, 1,458 sampled-image robustness, and 1,353 image atomic cases. All 4,196 supported cases in the selected suites passed, and the contributor reported zero GPU faults.

[J873g contributor report](https://github.com/aurora-silicon/mesa/pull/2395#issuecomment-7604310085)

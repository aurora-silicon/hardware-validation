# J700 forced-spill and default comparisons for Mesa #2414

The owner compared Mesa `206bcdea0af0f91d0a9f827a58473a47a1b8e065` with base `6f1dc33d86770beb26d7ddaf6255226d2cb6782d` on the same J700 boot with stock Fedora 44 kernel `7.3.0-58.fc44.aurora.aarch64` and Vulkan CTS 1.4.7.1. Loader traces confirmed the selected ICD in each arm.

For the 12 targeted 64-bit vec4 pipelines repeated three times with forced spilling, the base refused all 36 attempts and the candidate passed all 36. The control passed all three attempts in each arm. In the 225-case sweep, the base had 166 passes and 14 failures and the candidate had 178 passes and two failures, with 45 unsupported in each arm. The two framebuffer vec3 failures were present in both sweeps and remain tracked in #2415.

With default settings, both arms had 42,119 passes and 18,461 unsupported across 60,580 cases, with identical case outcomes. Across the full trial, pipeline-refusal messages fell from 144 to zero and the owner observed zero GPU faults or recoveries.

[Exact-head native comparison](https://github.com/aurora-silicon/mesa/pull/2414#issuecomment-7610815248) · [Separate vec3 issue](https://github.com/aurora-silicon/mesa/issues/2415)

# J713 native bounded SSBO comparison for Mesa #2421

J713 G16G compared exact Mesa `ef7e82bab123e25390c2625398c928c4823f33bd` with base `83742aa825b261ea7cdef8477345a4a155f9dc75`. All 25,210 Vulkan CTS outcomes matched. Both builds recorded 17,213 passes, 7,997 unsupported and zero failures. The lab reported zero GPU crashes.

The cases included 5,534 robustness2 checks plus SSBO layout, physical-address SSBO, compute, memory model, SPIR-V compute and buffer binding. The test measured CTS parity. Shader rewrite frequency and performance remain open.

[Exact J713 hardware report](https://github.com/aurora-silicon/mesa/pull/2421#issuecomment-7612626314)

# J813 native bounded SSBO comparison for Mesa #2421

J813 G17G compared exact Mesa `ef7e82bab123e25390c2625398c928c4823f33bd` with base `83742aa825b261ea7cdef8477345a4a155f9dc75` on the same boot. The contributor used release builds with shader caching disabled. All 20,811 Vulkan CTS outcomes matched. Both builds recorded 17,639 passes, 3,172 unsupported and zero failures or pipeline refusals. The contributor reported zero GPU recoveries.

The sample included robustness2 storage buffers, SSBO, GLSL atomics, primary dynamic rendering and basic compute pipelines.

[Exact J813 hardware report](https://github.com/aurora-silicon/mesa/pull/2421#issuecomment-7612643964)

# Mesa #2464 uniform atomics on J873g

The author tested exact Mesa `94d43cc80c9c32a8366af18510f8a3877a76454c` on J873g (M6, G18G B1). Four alternating A/B rounds per compute workload produced bit-identical output. Uniform append fell from 1.555 to 0.463 ms, divergent append from 1.484 to 0.490 ms, and atomic sum from 0.472 to 0.419 ms.

The tested Vulkan CTS groups reported 522 passes with zero failures or GPU faults, covering GLSL atomics, SPIR-V compute atomics and basic compute pipelines. [Author validation](https://github.com/aurora-silicon/mesa/pull/2464)

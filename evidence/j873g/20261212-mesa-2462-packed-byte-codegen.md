# Mesa #2462 packed byte code generation on J873g

The author tested exact Mesa `d40e23966dea70f9848f5ec428921c21f84371f7` on J873g (M6, G18G B1). In alternating A/B runs, packed byte load/store dispatch fell from 1.586 to 1.316 ms across four rounds, and byte-to-float dispatch fell from 1.734 to 1.640 ms across three rounds. Both workloads produced bit-identical output across the two arms.

The selected Vulkan CTS groups reported 2,032 passes with zero failures or GPU faults. They covered compute and graphics 8-bit storage, scalar conversions, randomized 8-bit SSBO and UBO layouts, and integer built-ins. [Author validation](https://github.com/aurora-silicon/mesa/pull/2462)

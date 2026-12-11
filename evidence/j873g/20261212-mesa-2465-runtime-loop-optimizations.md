# Mesa #2465 runtime loop optimizations on J873g

The author tested exact Mesa `7d339dad351b9496b746e5488e0b7bc733bcc634` on J873g (M6, G18G B1). Four alternating A/B rounds per workload produced bit-identical output. The 256-iteration runtime dot product fell from 13.697 to 4.500 ms, the runtime Hamming loop from 13.603 to 4.501 ms, and the strided stencil from 0.700 to 0.600 ms. The two runtime loops also matched bit for bit at iteration counts 253 and 3.

The selected Vulkan CTS groups reported 1,917 passes with zero failures or GPU faults. They covered loops, basic compute pipelines, SSBO and UBO layouts, compute subgroup arithmetic, and selection operators. [Author validation](https://github.com/aurora-silicon/mesa/pull/2465)

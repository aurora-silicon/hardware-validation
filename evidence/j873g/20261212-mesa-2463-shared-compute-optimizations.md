# Mesa #2463 shared compute optimizations on J873g

The author tested exact Mesa `3948310a1832325389347b2f79ba2f5150ddc70c` on J873g (M6, G18G B1). Four alternating A/B rounds per workload produced bit-identical outputs. The shared-memory tree reduction fell from 1.046 to 0.884 ms and from 122 to 73 instructions. The single-lane workload fell from 1.410 to 1.093 ms.

The selected Vulkan CTS groups reported 3,367 passes with zero failures or GPU faults. They covered basic compute pipelines, compute subgroup arithmetic and shuffle, compute 8-bit storage, and the shared-memory model. [Author validation](https://github.com/aurora-silicon/mesa/pull/2463)

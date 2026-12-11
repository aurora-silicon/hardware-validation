# Linux #5722 external host memory on J873g

The author tested exact Linux `c9390826bc4585354ae43ddb1f53c2d4538c3b72` on J873g (M6, T8152, G18G B1). The expected user-memory features and Vulkan external host memory support were advertised. The live API checks passed, including the expected rejection of incompatible access and binding combinations.

The CPU and GPU coherency trial passed 4,530 iterations with zero output mismatches. Selected Vulkan CTS groups passed 525 cases with zero failures, GPU faults or recoveries. [Author validation](https://github.com/aurora-silicon/linux/pull/5722)

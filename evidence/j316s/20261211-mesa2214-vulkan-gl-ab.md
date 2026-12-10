# J316s Vulkan and GL comparison for Mesa #2214

The operator compared exact Mesa candidate `bb865a5cdc783369e32fb1c843eeb429192cf7b0` against merge base `a81e8149476e` on J316s (M1 Pro, G13S, AGX2).

All 55,882 Vulkan and GL/GLES cases had identical results across the two arms. Two Vulkan general cases failed on both builds, and the same six GL/GLES warnings appeared in each. The report covers correctness on J316s.

[J316s operator report](https://github.com/aurora-silicon/mesa/pull/2214#issuecomment-7603422677)

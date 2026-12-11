# J700 forced-spill baseline for Mesa #2415

The Mesa #2414 author tested J700 (G17P) on native baseline `cf8c39c9382e160877237c267ab7192f1b3f4c28` using dEQP-VK 1.4.7.1. Across 225 64-bit subgroup ballot graphics and framebuffer cases, the default arm returned 180 passes, zero failures and 45 unsupported. With forced spilling, the result was 166 passes, 14 failures and 45 unsupported. The owner reported zero GPU journal messages.

Twelve failures were pipeline creation errors. The separate `subgroupbroadcastfirst_i64vec3vertex` case returned only 25–26 of 27 expected values in each of three baseline runs. The author reported identical compiled shader binaries for that case in the base and candidate DRM shim comparison. Native testing of #2414 at `206bcdea0af0f91d0a9f827a58473a47a1b8e065` remains pending.

[Native baseline and shim comparison](https://github.com/aurora-silicon/mesa/pull/2414) · [Incorrect-result issue](https://github.com/aurora-silicon/mesa/issues/2415)

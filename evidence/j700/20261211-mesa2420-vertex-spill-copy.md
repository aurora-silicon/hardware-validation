# J700 vertex spill COPY comparison for Mesa #2420

The author tested `60a062a4434edb6ad649e718eb65881305f7148c` against `83742aa825b261ea7cdef8477345a4a155f9dc75` on the same J700 G17P boot, using stock Fedora 44 kernel `7.3.0-58.fc44.aurora.aarch64`, Vulkan CTS 1.4.7.1 and per-arm AArch64 ICDs. Runs alternated between the two revisions with shader caches disabled.

The isolated forced-spill vertex subgroup broadcast case passed two of five times on base and five of five on the candidate. Both arms passed the plain vertex and forced-spill tessellation controls. KWin stayed running with zero GPU faults or recoveries. The median process wall times were 130.09 ms and 131.03 ms, including CTS setup and teardown. The small sample covers the tested result stability. J516s remains due.

[Exact-head native report](https://github.com/aurora-silicon/mesa/pull/2420) · [Related subgroup issue](https://github.com/aurora-silicon/mesa/issues/2415)

## Default-mode comparison and merge hold

In a separate J700 comparison at the same candidate and base, the default-mode CTS run covered 60,580 cases in each arm. The base recorded 42,118 passes and zero failures. The candidate recorded 42,116 passes and two failures, with 18,462 unsupported on each arm. Both new failures were graphics pipeline creation refusals. All other case outcomes matched, and the boot and KWin process were unchanged. The owner marked both regressions as merge blockers at this head.

[Default-mode comparison](https://github.com/aurora-silicon/mesa/pull/2420#issuecomment-7611488487) · [Merge hold](https://github.com/aurora-silicon/mesa/pull/2420#issuecomment-7611508890)

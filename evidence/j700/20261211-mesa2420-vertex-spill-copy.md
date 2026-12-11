# J700 vertex spill COPY comparison for Mesa #2420

The author tested `60a062a4434edb6ad649e718eb65881305f7148c` against `83742aa825b261ea7cdef8477345a4a155f9dc75` on the same J700 G17P boot, using stock Fedora 44 kernel `7.3.0-58.fc44.aurora.aarch64`, Vulkan CTS 1.4.7.1 and per-arm AArch64 ICDs. Runs alternated between the two revisions with shader caches disabled.

The isolated forced-spill vertex subgroup broadcast case passed two of five times on base and five of five on the candidate. Both arms passed the plain vertex and forced-spill tessellation controls. KWin stayed running with zero GPU faults or recoveries. The median process wall times were 130.09 ms and 131.03 ms, including CTS setup and teardown. The small sample covers the tested result stability. The wider default-mode comparison and J516s remain due.

[Exact-head native report](https://github.com/aurora-silicon/mesa/pull/2420) · [Related subgroup issue](https://github.com/aurora-silicon/mesa/issues/2415)

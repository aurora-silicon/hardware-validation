# J713 CTS comparison for Mesa #2422

J713 G16G ran `4587143d6ea953401136281de17368db97c2b823` against base `83742aa825b261ea7cdef8477345a4a155f9dc75`. All 13,031 Vulkan CTS case outcomes matched, both arms had zero failures, and the owner observed zero GPU crashes.

The run covered 7,550 cases across 16-bit arithmetic, precision and float controls, plus samples of GLSL built-ins, texture filtering and cooperative matrices. A further 5,481 covered subgroup, tessellation, geometry and SPIR-V graphics cases. The report records comparable outcomes and leaves fold hit counts unmeasured.

[Exact J713 report](https://github.com/aurora-silicon/mesa/pull/2422#issuecomment-7612256471)

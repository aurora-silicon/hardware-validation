# J813 compute and shader verification for Mesa #2383

The contributor reports a standalone release build of Mesa `6addf7444885a74fe70697a95ce67f64085a8eac` on J813 (M5 MacBook Air, G17G C0), running kernel `7.3.0-aurora-j813-g17sync+`.

All 3,243 Vulkan CTS cases passed across the API smoke, GLSL loop, GLSL indexing, compute pipeline, matrix and SPIR-V compute loop groups. All 287 executed Asahi tests passed and one was skipped. The contributor reported zero GPU faults.

[J813 contributor report](https://github.com/aurora-silicon/mesa/pull/2383#issuecomment-7602588069)

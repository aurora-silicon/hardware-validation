# J873g layered MSAA wide tilebuffer on Mesa #2442

The author tested Mesa `90b5518bb9b15b1fbe5bad243d4fd1f564bba803` against `1e621ac1673683a7d4bcdf2aec7cd24f9b4ba771` on J873g, an M6 Mac mini with a G18G B1 GPU, with the shader cache disabled. This run used Linux `7.3.0-aurora-j873-g18lmsaa+` with #5641's layered 48-byte sample support. Native Asahi reported 289 passes and one skip. [Author hardware report](https://github.com/aurora-silicon/mesa/pull/2442)

Across 4,050 Vulkan layered multisample-resolve cases, passes increased from 2,310 to 2,970. The author reported 882 unsupported cases, 198 remaining 64-byte spilling cases, zero regressions and zero GPU faults or hangs. The result covers the newer kernel pairing.

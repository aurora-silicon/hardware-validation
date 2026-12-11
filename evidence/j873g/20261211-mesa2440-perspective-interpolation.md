# J873g perspective interpolation on Mesa #2440

The author ran Mesa `23e4b105519debbd616e220f9a16138266358f1a` and baseline `24c79b2ac600f3394a3ca6235dd0bf5e8f919025` on a J873g M6 Mac mini (G18G B1) with saved Linux `7.3.0-aurora-j873-ave+` and the shader cache disabled. Native Asahi reported 289 passes and one skip. [Author hardware report](https://github.com/aurora-silicon/mesa/pull/2440)

All 852 supported Vulkan tessellation-evaluation subgroup cases passed, up from zero, and 213 cases stayed unsupported. A separate 507-case interpolation, projection, multisample, clipping and derivative sweep retained all 329 supported passes. The author saw zero regressions, GPU faults or hangs. The controlled projection probe also reported bit-exact constant-line output with the candidate while retaining its non-unit-W gradient result. A live Gallium OpenGL check remains pending.

## Exact Gallium comparison

At the same Mesa head and with the shader cache disabled, the author compared Gallium Asahi with llvmpipe in a surfaceless EGL/GLES3 lit-gears and projection probe. At 1x and 4x MSAA, zero of 262,144 bytes differed by more than two levels. The 2x run reported 0.880% differences at edges. The projection quad's interior differed by at most one level out of 255 at each sample count. No gear pixels saturated white or yellow, and no GPU faults were reported. [Author Gallium report](https://github.com/aurora-silicon/mesa/pull/2440#issuecomment-7620776931)

# J873g layered MSAA with kernel capability advertisement

The contributor paired Linux #5656 at `170fd3dae7e38a63792751a2ecbcd06a270a247a` and Mesa #2442 at `89602ccb6248dfa4c0c6d4c47fcde9a246e684d2` on J873g (T8152, G18G B1). The kernel ran in a guarded one-shot boot. GET_PARAMS returned `0x00d0018180000803` with bit 55 set. [Linux hardware report](https://github.com/aurora-silicon/linux/pull/5656)

With bit 55 present, the 3-layer clear, resolve and readback using two RGB565 and one RGBA8 color attachments passed at both 2x and 4x, with zero bad pixels across 3,072 pixels per attachment. The 4,050-case layered multisample-resolve comparison against Mesa `1e621ac16736` increased from 2,310 to 2,970 passes, with no regressions or GPU faults. The contributor reported 289 Asahi suite passes on the Mesa candidate. [Mesa hardware report](https://github.com/aurora-silicon/mesa/pull/2442#issuecomment-7621675697)

The same Mesa candidate on the saved pre-#5641 kernel `7.3.0-aurora-j873-ave+`, with bit 55 absent, retained the 32 KiB layered layout. Its 100-format `layers_3` comparison against Mesa `1e621ac16736` held at 70 passes for each build, with no regressions or GPU faults. Host tests covered the disabled admission flag. [Saved-kernel comparison](https://github.com/aurora-silicon/mesa/pull/2442#issuecomment-7621675697)

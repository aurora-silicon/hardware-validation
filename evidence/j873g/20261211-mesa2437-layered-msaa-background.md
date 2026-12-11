# J873g layered MSAA backgrounds on Mesa #2437

The author tested Mesa `d978d701132f8537c492dda795d0d2e77225b8e0` against its direct parent `b9dd1cf063edd381a1a46b10ccbe12ae84623a0e` on J873g, an M6 Mac mini with a G18G B1 GPU, on its saved Linux kernel `7.3.0-aurora-j873-ave+ #1`. The native Asahi suite reported 289 passes, one skip and zero failures, including the layered 2x and 4x background fixture. [Author hardware report](https://github.com/aurora-silicon/mesa/pull/2437)

Across 4,074 layered multisample-resolve cases spanning render passes, render passes 2 and dynamic rendering, passes rose from 24 to 2,334, an increase of 2,310. The author reported zero regressions, device losses, GPU faults or kernel refusals. The report identifies 858 cases that exceed the layered tilebuffer budget and stay cleanly refused. It gives no full breakdown of the other cases.

This run used the saved kernel. The separate 48-byte layered MSAA kernel trial is recorded with Linux #5641.

## Containment branch retest

The author tested follow-up head `6d2f158bfdd08c58754a2c652a834b9b96882be1` on J873g using the saved Linux kernel `7.3.0-aurora-j873-ave+ #1`. Native Asahi reported 289 passes, and the layered render-pass resolve comparison reported 2,310 newly passing cases relative to `b9dd1cf063e`, with zero regressions or GPU faults. The follow-up caps layered background shader admission at 16 bytes per sample and tests wide resident keys, direct spill keys and the resident subset passed by the Borealis caller. The measurements apply to the follow-up branch head. [Author containment report](https://github.com/aurora-silicon/mesa/pull/2437#issuecomment-7619444062)

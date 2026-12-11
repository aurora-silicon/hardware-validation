# J873g layered MSAA backgrounds on Mesa #2437

The author tested Mesa `d978d701132f8537c492dda795d0d2e77225b8e0` against its direct parent `b9dd1cf063edd381a1a46b10ccbe12ae84623a0e` on J873g, an M6 Mac mini with a G18G B1 GPU, on its saved Linux kernel `7.3.0-aurora-j873-ave+ #1`. The native Asahi suite reported 289 passes, one skip and zero failures, including the layered 2x and 4x background fixture. [Author hardware report](https://github.com/aurora-silicon/mesa/pull/2437)

Across 4,074 layered multisample-resolve cases spanning render passes, render passes 2 and dynamic rendering, passes rose from 24 to 2,334, an increase of 2,310. The author reported zero regressions, device losses, GPU faults or kernel refusals. The report identifies 858 cases that exceed the layered tilebuffer budget and stay cleanly refused. It gives no full breakdown of the other cases.

This run used the saved kernel. The separate 48-byte layered MSAA kernel trial is recorded with Linux #5641.

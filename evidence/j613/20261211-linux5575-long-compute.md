# J613 mixed GPU scheduling verification for Linux #5575

The operator one-shot booted Linux `30a9c147754301386e91c2a1c6ecd031d1896a93` on J613 (M3 MacBook Air, T8122) with the default command line. The exact candidate passed all 11 gpubench scenarios with zero GPU faults, device losses or failed units. Five scenarios included 400 ms compute beside rendering. Their measured maximum render waits ranged from 552 to 933 ms. The saved-kernel comparison in this session covered short dispatches. The previously observed default-kernel device loss during 400 ms compute was recorded separately.

The reported J516s stacked boot at the same PR head covered the non-T8122 path. It passed GPU smoke and three s2idle and three deep cycles, with HDMI lit after resume and zero GPU fault or recovery lines.

A separate J713 test at this head lost its device with rendering beside a 400 ms dispatch. The saved J713 kernel also lost the device in two of five such runs, while five compute-only controls passed. The M4 path remains tracked under Linux #5583.

[J613 exact-head report](https://github.com/aurora-silicon/linux/pull/5575#issuecomment-7604674090) · [J516s stacked report](https://github.com/aurora-silicon/linux/pull/5575#issuecomment-7603979797) · [J713 comparison](https://github.com/aurora-silicon/linux/pull/5575#issuecomment-7604323108)

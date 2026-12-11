# J713 external display pacing on Linux #5644

The author tested candidate driver files byte-identical to Linux `d2fa1d0bbdb0f0ab8429c47e2fd23e81198a9a22` on a J713 M4 MacBook Air with a 2560×1440, 99.90 Hz monitor through a USB-C dock and the lid closed. The candidate used one direct swap in flight. The incremental kernel build was `7.3.0-1-57.11-ARCH`; the report identifies the base and the changed-file equivalence. [Author hardware report](https://github.com/aurora-silicon/linux/pull/5644)

The author reports 300 of 300 test-client frames presented, all 407 measured flips one refresh apart, and 1,617 of 1,618 presents meeting their refresh while dragging windows. A DPMS cycle and a deep suspend/resume each kept the external display working. The post-cycle measurements reported 394 of 402 flips one refresh apart and 1,535 of 1,571 while dragging, with KWin still running. No failed units, new kernel errors or AppArmor denials were reported.

The measured run used direct scanout on one monitor. The report leaves higher resolutions and refresh rates, peer displays, the copied-frame path and the other affected boards for separate validation.

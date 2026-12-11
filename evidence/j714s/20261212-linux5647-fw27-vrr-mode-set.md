# Linux #5647 firmware 27 HDMI VRR on J714s

The contributor tested J714s M5 Pro (Mac17,9) with firmware 27 and an LG G5 over HDMI at 4K 144 Hz. The test kernel used Linux #5647's earlier head, reported as `6046b91`, on main `9ece2d8`. This records the earlier author run. [Linux #5647 test report](https://github.com/aurora-silicon/linux/pull/5647)

VRR, 60 Hz and 144 Hz transitions, reload and DPMS off/on completed seven mode sets. The TV reported active VRR and a full picture after each step. The logs showed the 40 Hz minimum and adaptive-sync range with no DCP crashes or DART faults. Firmware accepted every minimum request. The refusal path remains unobserved on hardware.

The rebased PR head `e00e2d3ae8ee3dc726702ab90c9b0c0c12871204` has author-reported host build and KUnit results. Its native validation remains pending.

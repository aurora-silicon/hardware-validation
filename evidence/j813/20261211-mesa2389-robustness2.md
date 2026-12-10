# J813 robustness verification for Mesa #2389

The contributor ran a release build of exact Mesa `cf10ed63784042cfbb48bf2ffa97ddae0b088eef` on J813 (M5, G17G C0), running Linux `7.3.0-aurora-j813-g17sync+` with the Mesa shader cache disabled.

All eight API smoke cases passed. The seven listed robustness2 binding subsets sum to 37,746 supported passes across texel buffers, images, buffers and vertex bindings. Combined with smoke, that is 37,754 supported passes. The report also records 8,792 unsupported cases, zero failures and zero GPU faults. The Asahi suite passed all 288 executed tests with one skip.

[J813 contributor report](https://github.com/aurora-silicon/mesa/pull/2389#issuecomment-7603451403)

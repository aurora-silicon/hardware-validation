# J616s Mesa #2409 FP8 conversion

The contributor tested Mesa `e82d04b393a5c1826cd2c49ea251aed6bdda5ae9` on J616s with kernel `7.3.0-m4.273`. Both FSR 4.1 timing arms included #2406. With #2409, the 12-pass compute benchmark fell from 14.46 to 13.64 ms and the application GPU timing fell from 20.55 to 18.75 ms. Output was bit-identical.

The cooperative-matrix and FP8 conversion CTS comparisons against aurora-wip reported zero differences. The contributor also reported exact results in the on-GPU rounding and denormal controls and zero GPU recoveries. The reported hardware run covered J616s.

[Contributor timing and CTS results](https://github.com/aurora-silicon/mesa/pull/2409)

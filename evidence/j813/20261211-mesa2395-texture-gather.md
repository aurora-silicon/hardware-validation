# J813 texture gather verification for Mesa #2395

The contributor tested Mesa `c182288f787a32f4fdd47f241002287e4e7d4f15` on J813 (M5, G17G C0), using Borealis on Linux `7.3.0-aurora-j813-g17sync+` with a release Mesa build and shader cache disabled.

All 2,612 supported cases passed. This included eight API smoke, 2,028 texture gather, 96 texelfetch and 480 texelfetchoffset cases. The texture gather selection had 1,146 unsupported cases. The contributor reported zero GPU faults.

[J813 contributor report](https://github.com/aurora-silicon/mesa/pull/2395#issuecomment-7604442031)

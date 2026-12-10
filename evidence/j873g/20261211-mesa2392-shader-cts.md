# J873g shader verification for Mesa #2392

The contributor tested exact Mesa candidate `9ab91aacdddc15d82d282caec2527af1a289efe3` on J873g (M6, G18G B1) with Linux `7.3.0-aurora-j873-avd+`, in a release build with shader cache disabled. The contributor's comparison base included the Mesa #2390 change.

The pack/unpack subset improved from 51/52 to 52/52. All eight API smoke cases, 722 supported integer cases and 65 supported common-function cases passed, for 847 supported passes and 46 unsupported cases across the selection. The operator reported zero GPU faults.

[J873g contributor report](https://github.com/aurora-silicon/mesa/pull/2392#issuecomment-7603941021)

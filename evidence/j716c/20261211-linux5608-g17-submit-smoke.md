# J716c G17 submit smoke and performance comparison for Linux #5608

The author reported six of six Vulkan smoke cases passed on J716c (M5 Max), with no GPU faults or failed units. Two warm game runs reported 66.54 and 66.66 frames per second, averaging 66.60 against a 66.38 baseline.

The PR lists the native boot as `bd3672a0c637`, which the author reports contains code identical to PR head `a8614abecefd8289b313c072fddf4ecffad3aea0`. The reported native boot revision did not resolve in the public Aurora Linux repository. The PR distinguishes that boot from the exact-head arm64 build and KUnit results.

[Author's reported J716c comparison](https://github.com/aurora-silicon/linux/pull/5608)

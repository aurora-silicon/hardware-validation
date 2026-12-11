# Mesa #2444 J873g packed 4:2:2 YCbCr control

The contributor tested exact Mesa candidate `e2da8f7b54f11250771f8951e9771ccd876bdc46` on J873g (T8152, G18G B1). The packed 4:2:2 UNORM conversion subset passed 2,488 of 6,400 cases, with no failures or GPU faults. This is a conversion control for G18G. The A/B showing the new format and copy coverage was on J274. [Contributor report](https://github.com/aurora-silicon/mesa/pull/2444)

The later exact-head transfer receipt on kernel `7.3.0-aurora-j873-ave+` adds 12,448 passes across 16,832 packed 4:2:2 copy cases and eight of eight single-plane copy passes. The contributor reported zero failures, regressions or GPU faults. [Exact transfer results](https://github.com/aurora-silicon/mesa/pull/2444#issuecomment-7622364821)

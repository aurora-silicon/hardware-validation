# J713 cooling-device registration comparison for Linux #5596

The lab booted one-shot kernel `7ec74e9b1544` and matching device trees, including `d7c28f7b31d56c266e24576a39e0a8d260d2f59a` and thirteen other PR heads. J713 completed the boot, GPU smoke and three s2idle cycles with zero oopses or failed units, then returned to its saved kernel.

Both CPU cluster cooling-device names appeared once on the saved kernel and twice on the candidate. The report identifies the existing Apple PMP registration and the additional cpufreq OF registration enabled by the new cooling provider declarations. GPU and CPU cooling devices stayed at state zero during the smoke, and the measured cluster limits were unchanged. The test did not exercise simultaneous CPU and GPU load, mapped cooling states, or J773g.

[J713 hardware report](https://github.com/aurora-silicon/linux/pull/5596#issuecomment-7611985227)

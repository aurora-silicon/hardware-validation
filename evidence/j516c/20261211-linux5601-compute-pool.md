# J516c Linux #5601 shared compute pool

The contributor tested exact Linux change `87c9c58f4ebc796229762cd9f5187087066c2f28` in integration build `931521e1c436` with #4168 on J516c, firmware 27.2. The compute regression checks passed with zero recoveries. Vulkan benchmarks passed 9/9 bit-exact and the GL benchmarks passed 6/6. The contributor recorded 4,491 compute submissions with zero recoveries, aborts, drain failures or invalidations. A standalone boot of the PR atop main was outside the trial.

[Contributor hardware report](https://github.com/aurora-silicon/linux/pull/5601)

# Mesa #2471 static occupancy guard and compute load batching on J873g

The contributor built assertion-enabled and release Mesa at exact `09f78abbe41718e07163df97276b2f0039c28a38` on Mac mini M6 J873g (T8152, G18G B1, firmware 26B123). The assertion-enabled compiler suite passed 2,478 tests with one skip and zero failures, including both targeted load-scheduling cases.

Interleaved Vulkan compute A/B used two rounds of 11 dispatches with the shader cache disabled. The output hashes were bit-exact. Device-load benchmarks improved by 19.0–27.5%, the two-load loop by 20.1%, and the shared-load workload by 4.7%. The 83-GPR, 1,024-thread guard retained 83 GPRs, 1,024 resident threads and zero spills or fills, with no timing regression reported. Borealis Vulkan CTS passed 2,144 cases with zero failures or GPU faults. The contributor has not reported a native run on other G18 models. [Contributor results](https://github.com/aurora-silicon/mesa/pull/2471)

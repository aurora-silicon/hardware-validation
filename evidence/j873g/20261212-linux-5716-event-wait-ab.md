# Linux #5716 G18 event wait on J873g

The author compared exact Linux `d6902e62a4060e5ae8e963e570ee4181f4859c24` with `e5ba1cbb1dd9` on J873g (M6, G18G B1), using the same Borealis ICD and workloads. The candidate passed 6,600 selected Vulkan CTS cases with zero failures or GPU faults. The compute output hashes matched and the saved kernel was restored. [Author validation](https://github.com/aurora-silicon/linux/pull/5716)

| Workload | Baseline timer IRQs | Candidate timer IRQs | Baseline latency | Candidate latency |
| --- | ---: | ---: | --- | --- |
| 1,000 short compute dispatches | 5,971 | 1,296 | 0.261 ms per dispatch | 0.268 ms per dispatch |
| 30 long compute dispatches | 2,040 | 456 | 1.679 ms per dispatch | 1.729 ms per dispatch |
| 32-pass render and events | 21,502 | 3,390 | 13.7–15.2 / 20.3–26.0 ms | 14.1–15.5 / 22.6–25.6 ms |

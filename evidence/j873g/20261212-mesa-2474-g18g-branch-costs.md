# Mesa #2474 branch thresholds and SFU costs on J873g

The contributor built assertion-enabled and release Mesa at exact `cd625cfe57d4fe7d8f8f8debe47391a39b7e9f36` on Mac mini M6 J873g (T8152, G18G B1, firmware 26B123). The assertion-enabled compiler suite passed 2,478 tests. Borealis Vulkan CTS passed 930 cases with no failures or GPU faults.

Interleaved Vulkan A/B used two rounds of 11 runs per arm, with the shader cache disabled. Untaken paths improved by 38.4% for a uniform compute branch, 36.2% for a divergent compute SFU branch, and 29.8% for a fragment branch. The measured taken-path changes were +0.1% and −0.2%. Output hashes were bit-exact with no increase in GPR usage. [Contributor results](https://github.com/aurora-silicon/mesa/pull/2474)

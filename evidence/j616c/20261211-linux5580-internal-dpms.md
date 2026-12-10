# J616c internal display DPMS verification for Linux #5580

The contributor tested exact Linux candidate `0d48d02a9a86a3129309a5cc5d7d74dd5e8a1bbf` on J616c (M4 Max, T6041), using display firmware 27.2. The system booted with zero failed units, and the primary plane advertised XR24 and XB24.

The display controller logged successful property setup at boot and after both consecutive DPMS off/on cycles, with zero refusals. The display KUnit report lists 455 passes, one skip and zero failures, including 6/6 T6041 wake tests. Live suspend and the power-on error-unwind path were outside this run.

[J616c hardware verification](https://github.com/aurora-silicon/linux/pull/5580)

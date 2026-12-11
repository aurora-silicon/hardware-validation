# Linux #5729 H15 linear HWX ANE execution on J516c

The contributor verified the loaded `ane_h16_hwx` and `ane_h16_program` module build IDs from exact Linux `35c3b0921973b11c5bdd88bdabd9fb25101c47c1` on J516c (M3 Max, T6031, 27.2 firmware, bring-up kernel `7.3.0-11-1.4-fw272`). The run used ANE ABI 3 and no ANE overrides. Each execution started with a poisoned output buffer.

| Workload | Jobs | Median host execution | Result |
| --- | ---: | ---: | --- |
| FP16 add, 128 × 128 | 1,000 | 405.6 µs | All 16,384 values matched the CPU reference exactly |
| Chain16 | 1,000 | 387.7 µs | 55,455 values exact, 10,081 within one FP16 ULP |
| Chain16 after runtime wake | 1,000 | 382.2 µs | Byte-identical to outputs before power-down |

The driver counted 3,000 jobs with no DART faults or timeouts. Runtime wake took 19 ms with zero firmware restarts. There were no new kernel errors or logged AVC denials. The baseline `systemd-growfs-root.service` failure persisted. Extended H15 scratch and hardware regressions on the other shared-backend generations remain unverified. [Contributor test report](https://github.com/aurora-silicon/linux/pull/5729)

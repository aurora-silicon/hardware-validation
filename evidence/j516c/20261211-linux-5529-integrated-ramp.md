# J516c GPU ramp with Linux #5529 integrated

The [M3 Max report](https://github.com/aurora-silicon/linux/pull/5529#issuecomment-7605249588) covers T6031 on firmware 27.2. The integration kernel `7.3.0-11-1.4-fw272` at `97ba411d9665` carried the three changes through `ac7f882a1c01`. Its build ID was `623163ff2060d1629b3114c318d8495e0c97fea5`.

Across 72 iterations in ten seconds, the tester measured 9.26 TFLOPS at 0.178 seconds and 12.00 TFLOPS at 0.315 seconds, then about 11.92 TFLOPS with both requested and effective state at S8. Vulkan FP32 FMA reached a median of 11.91 TFLOPS. The 256 MiB copy measured 341.54 GB/s median and all six OpenGL checks passed. The tester reported no sensor errors, clock caps, recoveries, warnings, oops or DART faults.

This result covers an integrated build. The separate J773g base comparison measures a different device and workload.

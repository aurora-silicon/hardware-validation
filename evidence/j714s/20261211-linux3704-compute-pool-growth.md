# J714s compute pool growth and graphics regression check for Linux #3704

The contributor tested exact Linux head `35da16ea3c67137e5d56e1db7f4d284d40092767` on J714s M5 Pro with the system Borealis ICD at `54e6c4569d8`. The instrumented compute-pool trial at kernel `7.3.0-m5-pr3704kp` completed 5,083 iterations. All small compute and ray-query dispatches were correct, with one reported pool-growth hit per iteration. No submit refusals, GPU recoveries, lost devices or kernel warnings were recorded. The return count was unavailable.

A separate exact-head boot at `7.3.0-m5-pr3704b` measured 74.383 FPS in the GTA V control with zero GPU faults. That result falls within the reported 73.55–74.84 FPS range for recent main builds, which used older ICDs. The operator returned the machine to its stock kernel.

[J714s contributor report](https://github.com/aurora-silicon/linux/pull/3704#issuecomment-7602194323)

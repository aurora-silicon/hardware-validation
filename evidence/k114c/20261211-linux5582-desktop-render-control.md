# K114c desktop render control for Linux #5582

The contributor ran a module carrying the Linux #5582 change on a K114c M5 Max, on base `1a00e4e81` with kernel `7.3.0-k114c-ARCH-m5-3in1r2`.

During a desktop session and service restart with 40 of 58 logical queues in use, Hyprland stayed up and the deferred uncached-object counters remained at zero. This run covered ordinary desktop operation below queue exhaustion. The error path addressed by the change was outside the exercised workload. The PR also records two passing KUnit cases on its exact candidate.

[K114c contributor report](https://github.com/aurora-silicon/linux/pull/5582)

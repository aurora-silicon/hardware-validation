# K114s Linux #5594 reboot comparison

K114s tested exact Linux `445142ae3f6a61468b6e4ea0a32ecf9639d1798a` from cloud-build artifact 16482804116. Five trial reboots had shutdown-to-journal gaps of 19, 23, 23, 23 and 23 seconds. The first four trial-to-trial reboots took 37, 41, 41 and 42 seconds wall time. Two exact base `8b06c2bae9f9` reboots had journal gaps of 142 and 141 seconds. The trial used `aurora_defconfig` and the base used the Edge config.

The final transition from the trial returned to saved `0bb278a539f2` in 43 seconds. GRUB reported success, SELinux was Enforcing and zero units failed. The current default still uses the saved kernel.

[Exact reboot comparison](https://github.com/aurora-silicon/linux/pull/5594#issuecomment-7609386520) · [Initial trial log summary](https://github.com/aurora-silicon/linux/issues/5592#issuecomment-7606163136) · [Saved-default crash report](https://github.com/aurora-silicon/linux/issues/5592#issuecomment-7606483794)

## Released Edge qualification

The owner ran four kernel-only one-shot reboots on published Edge `84c0668c037fe1c6f32f87058b1c02d5bb748d4f`, the #5594 landing. All four completed in 22–23 seconds with Wi-Fi and the dock up. The owner observed no SError or oops. The comparable run leaving saved `0bb278a539f2` took 137 seconds.

The owner verified the return to saved with boot success and zero failed units, then released K114s. This qualification covers reboot and the observed Wi-Fi and dock availability. GPU, display and sleep qualification remain open.

[Published Edge workflow](https://github.com/aurora-silicon/linux/actions/runs/48711803517) · [Landed source](https://github.com/aurora-silicon/linux/commit/84c0668c037fe1c6f32f87058b1c02d5bb748d4f)

## Deep-sleep follow-up

The first deep sleep on published `84c0668c037f` logged an AOP firmware crash and woke after about three seconds of a requested 20-second sleep. Subsequent sleeps on that boot ran with AOP unavailable. The saved `0bb278a539f2` control passed three of three deep sleeps. It also completed one clean 19-second reboot immediately after the sleep checks.

The initial comparison used one candidate boot and different starting uptimes for the candidate and saved control, 47 and 820 seconds. The owner withdrew the saved-default promotion request and is repeating both arms from fresh boots. The earlier one-shot reboot timings remain recorded above.

# J873g G18 frequency telemetry on Linux #5703

On the `13467d1394f0` candidate, the contributor observed 502 MHz at idle and 1,735 MHz under a saturating workload, with current and maximum frequency reported in DRM fdinfo. The reported frequency returned to 502 MHz when the workload stopped. Idle mailbox IRQs were 1.0/s for GFX and 39.5/s for GFX1, matching the reported baseline. The contributor observed zero errors, warnings or quarantines. [Exact candidate report](https://github.com/aurora-silicon/linux/pull/5703#issuecomment-7631896147)

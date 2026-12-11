# J413 SEP biometric resume control before Linux #5643

The J413 M2 Air ran its saved Edge kernel, `7.3.0-38bfb6b2bd37-48750247646.1-aurora-edge`, built from `38bfb6b2bd3762d3524abd68f20247e12650d38d`. This kernel preceded the resume fix. [Edge build](https://github.com/aurora-silicon/linux/actions/runs/48750247646) · [Resume fix](https://github.com/aurora-silicon/linux/pull/5643) · [Regression report](https://github.com/aurora-silicon/linux/issues/5640)

The operator stopped fprintd, then polled `/dev/sep-bio` with open and close calls across three RTC-triggered suspend-to-idle cycles. Each cycle reproduced the transient `EBUSY` response after thaw. The test recorded four, three and five `EBUSY` responses, respectively. The first successful opens came 5, 3 and 7 ms after thaw. The three post-thaw windows also yielded 8,048 successful opens and no other errors.

The operator restarted fprintd and confirmed the fingerprint device was present, the Touch ID diagnostic was ready and the sensor was online with zero gated events. This was a no-finger control. The saved kernel and boot default stayed in place. The successor kernel and ordinary fingerprint unlock require separate trials.

# K114s M5 Pro Touch ID device-open check after Linux #5643

On K114s M5 Pro (T6050), the lab booted exact Linux `c0f2c875bcdd2c7370bca46c54f8e4837f7e1b94` for a one-shot and exercised three RTC-triggered suspend-to-idle cycles. The Touch ID readiness check passed and device opens returned zero EBUSY errors during all three post-thaw windows. The fingerprint reader was still listed after the test. The lab restored the saved kernel.

The saved kernel `2e26e1528377` control reproduced EBUSY on all three wakes. This run tested device-open recovery with the fingerprint daemon stopped. A normal fingerprint match and deep sleep remain separate checks. [Lab result](https://github.com/aurora-silicon/linux/issues/5640#issuecomment-7627975317)

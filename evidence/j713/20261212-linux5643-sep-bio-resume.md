# J713 M4 Air Touch ID device-open check after Linux #5643

On J713 M4 Air (T8132), the lab booted exact Linux `c0f2c875bcdd2c7370bca46c54f8e4837f7e1b94` for a one-shot and exercised three RTC-triggered suspend-to-idle cycles. The Touch ID readiness check passed and device opens returned zero EBUSY errors during all three post-thaw windows. The fingerprint reader was still listed after the test. The lab restored the saved kernel.

The saved kernel `3ab95c81a636` control predated the lease change and returned zero EBUSY errors. This run tested device-open recovery with the fingerprint daemon stopped. A normal fingerprint match and deep sleep remain separate checks. [Lab result](https://github.com/aurora-silicon/linux/issues/5640#issuecomment-7627975317)

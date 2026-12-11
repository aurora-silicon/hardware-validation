# J316s Touch ID device-open control for Linux #5640

On J316s (T6000), the saved Edge kernel `8b06c2bae9f9` returned 2, 2 and 5 EBUSY errors across three successful suspend-to-idle wakes. The lab exercised the device-open path without a fingerprint match and restarted fprintd when finished.

A separate guarded one-shot selected the fallback kernel before reaching the candidate. The lab verified its return to the saved kernel. A candidate run on J316s and the original J314s fingerprint match after sleep remain pending. [Lab result](https://github.com/aurora-silicon/linux/issues/5640#issuecomment-7618459817)

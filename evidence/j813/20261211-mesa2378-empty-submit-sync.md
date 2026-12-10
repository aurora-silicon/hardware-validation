# J813 synchronization CTS on Mesa #2378

The contributor reports a standalone J813 (M5, G17G C0) release build at exact Mesa head `6968f3bfcf893d11cdbf8e614a986194561f3ae8`, with Linux `7.3.0-aurora-j813-avd+` and firmware 27.3. The Asahi Meson suite recorded 287 passes and one skip. The two basic binary semaphore CTS subsets passed 5/5 and 6/6.

The timeline semaphore A/B recorded 2,565 passes and 315 failures on the candidate, versus 2,560 passes and 320 failures on parent `5c2cb66c71c`. The contributor attributes the remaining failures to the existing M5 image-blit issue. No GPU faults were reported.

[J813 standalone contributor report](https://github.com/aurora-silicon/mesa/pull/2378#issuecomment-7601763112)

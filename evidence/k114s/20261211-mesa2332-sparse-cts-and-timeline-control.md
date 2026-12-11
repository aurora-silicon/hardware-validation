# K114s sparse CTS and timeline semaphore observations

K114s M5 Pro compared Mesa #2332 at `41a6f9283395fd5a0ecbfec369bbecc74564cbb9` against base `652b96c7ca41` across 16,209 Vulkan CTS cases. The base had 12,185 passes and 22 failures. The candidate had 12,183 passes and 24 failures. Both had 4,002 unsupported cases. Every failure was in the multi-queue timeline semaphore group. All sparse cases passed on both arms, with zero GPU crashes.

The owner repeated the 26 cases that failed in either arm. Seventeen failed on every repeat on both builds. One other case failed in two of five base repeats and one of five candidate repeats. The row covers sparse CTS behavior on this machine. Flush counts and performance remain open.

A separate K114s sample for issue #2423 recorded 50 wrong image results across 342 timeline semaphore cases. The owner observed the behavior on both a previously published base and a #2421 candidate, with zero GPU crashes or faults. The sample used saved Edge `0bb278a539f2`. Results on a newer kernel and other Macs remain open.

[Exact #2332 hardware report](https://github.com/aurora-silicon/mesa/pull/2332#issuecomment-7613098322) · [Separate timeline issue](https://github.com/aurora-silicon/mesa/issues/2423)

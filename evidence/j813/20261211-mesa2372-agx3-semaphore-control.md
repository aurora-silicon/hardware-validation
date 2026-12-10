# Mesa #2372 AGX3 semaphore control on J813

On J813 (13-inch M5 MacBook Air, G17G C0), the contributor tested Mesa `c484706bb7d9e6c631a3c3b564de0cfd25ad37aa` as the unaffected-family control for the AGX2 semaphore fix.

The selected legacy binary, synchronization2 binary and legacy timeline vertex-image CTS groups passed 103/103, 206/206 and 103/103. The author records zero GPU faults. The Asahi suite recorded 287 passes, one skip and zero failures, including a passing `hk_sync_prior` test.

[Exact-head lab results](https://github.com/aurora-silicon/mesa/pull/2372)

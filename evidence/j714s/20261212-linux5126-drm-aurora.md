# J714s GPU trials for [Linux #5126](https://github.com/aurora-silicon/linux/pull/5126)

Contributor reports through 12 December 2026. Each link identifies the trial or kit. These earlier results leave [df822600711f](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7642614507) unverified. Default-install status is unchanged.

| Driver revision | Reported result |
| --- | --- |
| [`2c57c52a294c`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7534458527) | KUnit passed 19/19 and GPUBench passed 30/30. Concurrent use hit device loss while the solo test passed 20/20. |
| [`4f27193f59bf`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7535787592) | KUnit passed 19/19. Compute slice had 315 passes and 85 skips. |
| [`a40d2e8`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7551071550) | KUnit passed 26/26. Cross-instance had 10,004 passes and zero failures. |
| [`e351e133`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7551162151) | KUnit passed 30/30 and handover passed. |
| [`f7c03486`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7575258365) | QUICK passed. GTA V completed below stock performance. |
| [`9fe56c0466fc`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7576375606) | QUICK passed. GTA V ran at 66.0 FPS against 77.9 stock. |
| [`a8cd34e26eb5`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7593909877) | QUICK failed on an empty CTS group. Same-VM submit took 3.458 ms against 1 ms. Shared render recovery dropped the innocent client. GTA V ran at 72.33 FPS. |
| [`6b33ef837a52`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7595515750) | Defer passed. QUICK still counted an empty group, shared render recovery failed and the cross-queue chain exceeded 60 s. |
| [`80b56dd1919f`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7597387836) | QUICK, defer and watchdog passed. GTA V ran at 73.57 FPS. The harness exit file disagreed with the successful benchmark JSON. |
| [`84cdc476d5b8`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7598998299) | QUICK, defer and watchdog passed. GTA V ran at 74.52 FPS. |
| [`25bd7ee774d4`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7602460826) | Probe KUnit passed 173/173. GTA V ran at 76.50 FPS with one flagged frame. No QUICK or watchdog rerun. |
| [`502fc47959a7`](https://github.com/aurora-silicon/linux/pull/5126) | GTA V ran at 75.73 FPS with zero GPU faults and 9/10 matching frames. |

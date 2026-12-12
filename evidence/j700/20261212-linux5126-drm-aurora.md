# J700 GPU trials for [Linux #5126](https://github.com/aurora-silicon/linux/pull/5126)

Contributor reports through 12 December 2026. Each link identifies the trial or kit. These earlier results leave [df822600711f](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7642614507) unverified. Default-install status is unchanged.

| Driver revision | Reported result |
| --- | --- |
| [`2c57c52a294c`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7534446217) | 239 passes and 88 unsupported cases. Module unload returned unevictable memory to zero. |
| [`4f27193f59bf`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7544541556) | Desktop and game passed with Mesa 2f94ca0851f8. |
| [`438df23`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7551071550) | Kit passed, including 355 cross-instance passes with zero failures. |
| [`c884186d`](https://github.com/aurora-silicon/linux/pull/5126) | Render-target CTS passed. Four idle cycles returned pinned memory to 79 MB. |
| [`8d55e5d9`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7574505462) | QUICK passed. |
| [`f7c03486`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7576012993) | QUICK passed on a fresh boot. |
| [`a8cd34e26eb5`](https://github.com/aurora-silicon/linux/pull/5126) | QUICK, latency and 5/5 hang checks passed. |
| [`65523f5a2229`](https://github.com/aurora-silicon/linux/pull/5126) | Occlusion improved from 0/81 to 81/81. Query pool had 19,256 passes and zero failures. |
| [`25bd7ee774d4`](https://github.com/aurora-silicon/linux/pull/5126) | QUICK and 4/4 hang checks passed. All four workers passed 20 mixed CTS rounds. |
| [`502fc47959a7`](https://github.com/aurora-silicon/linux/pull/5126) | QUICK, defer and hang checks passed. Occlusion passed 81/81 and 20 mixed CTS rounds ran without faults. |

# J516s Linux #5532 G16 fence-wait control

J516s ran `7.3.0-s3stack22` with #5531 and exact #5532 `447ee0ae7fab56dca75313e9aa2e80d107ec3bb3` on main `5ad369613e0a`. The synchronization slices passed 24 of 29 basic cases and 2,875 of 2,880 timeline-semaphore cases, with zero failures in either slice. GPU smoke and compute pipeline checks passed with zero GPU fault or recovery lines. HDMI stayed lit through three s2idle and three deep-sleep cycles.

[J516s stacked hardware report](https://github.com/aurora-silicon/linux/pull/5532#issuecomment-7608626549)

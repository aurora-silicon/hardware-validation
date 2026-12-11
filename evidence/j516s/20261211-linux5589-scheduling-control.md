# J516s Linux #5589 stacked scheduling control

J516s ran `7.3.0-s3stack21` with exact #5589 `2558ca35e20c8639bcffbe159ac05ec63e6bd9ab` and #5601, #5600 and #5603 on main `c76b8a1b0934`. The GPU smoke passed, the synchronization group returned 24 of 29 passes, and the owner reported zero GPU faults or recovery lines. HDMI stayed lit across three s2idle and three deep-sleep cycles.

J516s is outside the T8122/T8132 scheduling gate.

[Exact J516s stacked report](https://github.com/aurora-silicon/linux/pull/5589#issuecomment-7608378679)

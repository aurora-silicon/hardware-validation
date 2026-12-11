# J516s Linux #5601 compute pool control

The J516s no-regression trial ran `7.3.0-s3stack21` with exact Linux #5601 `87c9c58f4ebc796229762cd9f5187087066c2f28` plus #5600, #5603 and #5589 on main `c76b8a1b0934`. GPU smoke and the compute pipeline checks passed, and the synchronization group reported 24/29 passes. The owner saw zero GPU faults or recovery lines. HDMI stayed lit across three s2idle and three deep-sleep cycles.

[Stacked J516s hardware report](https://github.com/aurora-silicon/linux/pull/5601#issuecomment-7608375415)

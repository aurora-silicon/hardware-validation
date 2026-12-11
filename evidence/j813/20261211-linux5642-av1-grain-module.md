# J813 AV1 playback with scaler film grain

The author of Linux #5642 reports that an earlier out-of-tree module on a J813 M5 MacBook Air played AV1 with film grain through libva-v4l2-request and applied the grain in the scaler. The report gives no module revision, clip count, throughput, or image comparison. [Author's playback report](https://github.com/aurora-silicon/linux/pull/5642)

The draft head `80fa97e40344adfd91b0cb01a728968a3d57f70a` was build-tested, including a module build against the running J813 kernel. The playback result belongs to the earlier module. Exact native coverage of the draft, simultaneous scaling, rotation or crop, and M5 Pro/Max and M6 remain pending.

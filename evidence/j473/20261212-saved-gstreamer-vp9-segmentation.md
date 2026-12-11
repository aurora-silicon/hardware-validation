# J473 saved GStreamer VP9 segmentation failure

J473 on saved Linux `a83e69cc592b` and firmware 27.2 ran six 4K VP9 fixtures through the installed GStreamer stack. AVD was selected for all six. Profile 0 matched 38 of 60 expected hashes and Profile 2 matched 60 of 60. The run emitted 115 of 120 expected frames. All 17 mismatched and five missing frames were in Profile 0 segmentation-on ranges. The mode-switch fixture matched all 24 segmentation-off pictures. The kernel log recorded one AVD timeout and 20 DART translation faults.

The saved boot and both USB host roles were verified after the run. A comparison on a J473 replacement build containing the VP9 layout fix remains open. [VP9 layout fix](https://github.com/aurora-silicon/linux/pull/5553)

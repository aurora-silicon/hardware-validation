# J516s Linux #5581 queue-aging and suspend retest

The J516s operator used `7.3.0-s3stack18`, Linux `8b06c2bae9f9` with #5579 and #5581 head `f9363e8221911bdaf79b352049321cbfda801f9f`. Both mixed-priority Vulkan runs completed without LOW-queue starvation. The single-priority run completed 26,698 dispatches in 20 seconds.

The same boot completed 3/3 s2idle and 3/3 deep cycles with HDMI active at 3840×2160. The operator reported 24/29 synchronization cases passed and zero GPU fault/recovery lines. This is the stated stacked result.

[Operator report](https://github.com/aurora-silicon/linux/pull/5581#issuecomment-7606838631)

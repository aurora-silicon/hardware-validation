# Linux #5548 and #5550 audio teardown on J313

The contributor tested J313 (Apple M1, T8103, OS firmware 13.5) on the same `7.3.0-aurora-test+ #18` trial as the [scaler recovery check](20261211-linux5547-scaler-recovery.md), with combined source `3ab7c63a68c2` and boot ID prefix `5dbb9a53`. The contributor reported that both changed files from #5548 and all three from #5550 matched the submitted revisions.

- **Linux #5548 at `9ce4574dbdbc1bb0fb72f4ee01f68cfa642b901c`.** The DCP USB-C ALSA card registered. The audio component teardown completed while the userspace control remained open, with zero recorded deadlocks, oopses or warnings in the audio driver. The trial had no attached external DP or HDMI audio sink. [DCP audio report](https://github.com/aurora-silicon/linux/pull/5548)
- **Linux #5550 at `32b4141589ecd9f017cbb903fbc2fe7544c37a09`.** In a silent test with all four PCM substreams closed, the internal card disconnected cleanly and its last userspace control closed after card removal. The card rebound and the mixer controls returned. The report records zero volume-lock errors, oopses or warnings. Playback remained off throughout. [Internal audio report](https://github.com/aurora-silicon/linux/pull/5550)

Both reports cite the same boot's GPU, s2idle and Wi-Fi smoke pass and detection of Bluetooth and the internal panel. The trial covers teardown on T8103.

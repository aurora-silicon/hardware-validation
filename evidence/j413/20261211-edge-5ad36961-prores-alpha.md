# J413 installed ProRes color and alpha comparison

On signed saved Edge `5ad369613e0aaf16becb83f6a296e237a15029c7` with firmware 27.2, the media owner compared installed GStreamer and FFmpeg on ProRes 4444 and 4444 XQ. Hardware decode matched all 16 archived J473 color hashes in each pipeline. An alpha-required GStreamer path selected the hardware decoder and emitted zero frames for both alpha clips. Explicit software `avdec_prores` retained all eight frames and matched all 32 sampled alpha values.

On two clips with alpha starting after frame four, stock `decodebin` and `decodebin3` each emitted all 16 color frames with none of the eight late-alpha planes. Their explicit planar output paths emitted zero frames. Explicit software decode preserved the transition and matched all 32 sampled alpha values. The owner verified the signed loaded ProRes identity, observed zero scoped faults and released J413 with saved state verified.

[Saved Edge build](https://github.com/aurora-silicon/linux/actions/runs/48702933790)

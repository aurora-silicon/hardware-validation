# J473 saved Main 10 hardware transcode to natural EOS

On saved kernel `a83e69cc592b` and firmware 27.2, the installed GStreamer path decoded a synthetic 60-frame 4K Main 10 fixture, scaled it to 1080p P010 and encoded HEVC Main 10 using AVD, the Apple scaler and AVE. Both runs reached natural EOS with 60 frames and 60/60 matching presentation timestamps at every measured stage.

Both runs produced the same 1,021,579-byte stream, with SHA-256 `001d495622481a0d35ce5a17d1b51271df202521e3f64b7a50fd3e02b101ef2b`. Independent FFmpeg decoding confirmed 60/60 matching frame hashes. The J413 saved-boot comparison produced the same stream. There were zero scoped kernel faults, the saved boot was verified after the run and all three aliases were released.

Lab evidence is retained in `traces/codec/20261211-j473-media-peer-r6.bGkVyD0z/j473-main10-transcode-eof`.

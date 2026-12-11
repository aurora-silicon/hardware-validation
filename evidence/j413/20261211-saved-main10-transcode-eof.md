# J413 saved Main 10 hardware transcode to natural EOS

On saved kernel `876e1144deec` and firmware 27.2, the operator ran the installed GStreamer hardware transcode as a silent diagnostic from the login screen. Both runs of the same 60-frame 4K Main 10 input reached natural EOS. AVD, the Apple scaler, AVE and the parser preserved all 60 frames and presentation timestamps.

Both 1,021,579-byte 1080p Main 10 outputs matched the J473 saved-boot stream byte for byte. Independent decoding matched 60/60 frame hashes across both machines. There were zero scoped kernel faults. The saved boot verified after the run and the operator released both aliases.

Lab evidence is retained in `traces/codec/20261211-j473-media-production-follow.PGnSdI3A/j413-main10-transcode-eof`.

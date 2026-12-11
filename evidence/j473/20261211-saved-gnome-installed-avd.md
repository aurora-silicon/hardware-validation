# J473 installed 4K playback from a fresh GNOME session

The lab used the installed Fedora media stack on J473 after signing in to a fresh GNOME session. The Mac ran saved Linux `a83e69cc592b0fe3ac1d5943d602f7aff91ceb1b` with firmware 27.2. The 4K fixtures covered H.264 High 10, HEVC Main 10 and VP9 Profile 2.

- Firefox reached Apple AVD through VA-API on all three profiles. It reported 541 frames, three drops and 917 VA-API frame events.
- mpv selected VA-API hardware decoding and completed all three fixtures.
- GStreamer automatically selected the three V4L2 hardware decoders, reached EOS and matched all 540 reference frame MD5s.

The lab reported zero scoped faults and verified the saved boot, default command line, GRUB boot success, enforcing SELinux and zero failed units before releasing the machine at 10:57 AEDT.

Lab evidence is retained in `traces/codec/20261211-j473-media-jpeg-app.vc9XdzG0/j473-fresh-route-summary.tsv` and `traces/codec/20261124-m2mini-media-full/j473-decode.2PqDSRZt/results.tsv`.

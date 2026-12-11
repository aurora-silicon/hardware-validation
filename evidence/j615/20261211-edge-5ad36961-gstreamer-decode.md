# J615 installed GStreamer decode on Edge 5ad36961

The media owner used the installed GStreamer stateless hardware decoders on signed saved Edge `5ad369613e0aaf16becb83f6a296e237a15029c7` with firmware 27.2. All 360 visible frame hashes matched the software references across six 4K fixtures. H.264 High and High 10, HEVC Main and Main 10, and VP9 profiles 0 and 2 each matched 60 of 60 frames.

Four P210 fixtures covered H.264 and HEVC 4:2:2 10-bit at 720p and 4K. Each matched 12 of 12 reference frame hashes, for 48 of 48 total. All six native-plane hash lists also matched the archived J413 firmware 13.5 run. Both 4K P210 lists matched the archived J413 firmware 27.2 run.

The owner verified the loaded signed AVD identity, unchanged saved boot and installed packages, and zero scoped faults. These results apply to this saved Edge build and the tested decode paths.

[Saved Edge build](https://github.com/aurora-silicon/linux/actions/runs/48702933790) · [VP9 tracking PR](https://github.com/aurora-silicon/linux/pull/5553)

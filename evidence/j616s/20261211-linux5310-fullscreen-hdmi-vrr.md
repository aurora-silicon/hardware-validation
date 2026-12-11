# J616s fullscreen HDMI VRR trial for Linux #5310

The lab tested a guarded live VRR change on J616s with a Samsung S90F at 4K144 HDR. In fullscreen, 50 fps content produced display timestamps 20.0 ms apart without blanking. The driver readback changed when leaving fullscreen, but the measured HDMI pacing stayed variable. The test therefore established fullscreen enable with the candidate, with exit-to-fixed refresh still outstanding.

The owner reported one successful s2idle cycle and no crash or oops. Deep sleep and the television's own refresh readout were outside this check. The owner restored the saved Edge boot at 11:04 AEDT.

[J616s operator and issue report](https://github.com/aurora-silicon/linux/issues/5310#issuecomment-7604889369)

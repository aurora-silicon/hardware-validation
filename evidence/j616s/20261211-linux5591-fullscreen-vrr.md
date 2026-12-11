# J616s Linux #5591 fullscreen HDMI VRR

On J616s at exact Linux head `6c5317d03bbbc929c4dc042dd6ce226fe4d8c3b3`, GNOME enabled VRR for fullscreen content on a 4K 144 Hz HDMI TV and returned to fixed refresh on the desktop. The operator reported 30 switches, s2idle and deep-sleep coverage, zero failed flips and zero crashes.

The recovery revision `d02e2b482e86eff69305cfc4a817a83167f3d0ad` repeated the test on the S90F with kernel `7.3.0-aurora-vrrfix`. Fullscreen VRR and fixed desktop refresh passed in the SDR and PQ trial arms, including 30 switches, s2idle and deep sleep, with zero failed flips and zero crashes. The saved default kernel was restored.

The S90F Game Bar displayed HDR ON once around the 4K144 BT.2020/PQ and s2idle sequence. The standalone kit lacked Linux #5584. The post-wake PQ sample showed VRR enabled and the driver HDR service, InfoFrame and sent-valid flags clear. The TV indicator and driver capture were not time-aligned.

The later combined hold with #5584, #5591 and #5593 confirmed 3840×2160 at 144 Hz with HDR and VRR on in the S90F Game Bar. Linux reported PQ, VRR and an active HDR InfoFrame during the hold. A separate induced mode-repeat failure recovered in about 10 ms. Deep sleep passed, no crashes were reported and the saved Edge kernel returned. The brief blank on fullscreen transitions remains under review.

[Initial operator report](https://github.com/aurora-silicon/linux/pull/5591#issuecomment-7606163953) · [Recovery-revision report](https://github.com/aurora-silicon/linux/pull/5591#issuecomment-7607943927) · [Standalone S90F observation](https://github.com/aurora-silicon/linux/pull/5584#issuecomment-7607923184) · [Combined TV report](https://github.com/aurora-silicon/linux/pull/5591#issuecomment-7608361843)

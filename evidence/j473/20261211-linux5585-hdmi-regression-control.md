# J473 HDMI regression control for Linux #5585

The contributor tested the Linux `d4b3ceeff9b0f785713567341ae345529737082d` module on J473 (M2 Mac mini, T8112). HDMI picture remained available and two s2idle cycles completed. The HDMI HDCP state stayed at Desired both before and with the change, so this run covers ordinary display and resume behavior. The J616s report covers the positive Type 0 authentication result.

[J473 contributor report](https://github.com/aurora-silicon/linux/pull/5585)

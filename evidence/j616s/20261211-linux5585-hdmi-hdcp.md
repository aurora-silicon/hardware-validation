# J616s HDMI HDCP verification for Linux #5585

The contributor tested the `appledrm.ko` change at Linux head `d4b3ceeff9b0f785713567341ae345529737082d` on a one-shot Edge `876e1144` boot on J616s (M4 Pro, firmware 27.2). The HDMI display was a Samsung S90F.

Before the change, the Type 0 request reauthenticated about every 0.9 seconds. With the change, the contributor observed one authentication in 12 seconds and all five mixed Type 0 and Type 1 requests stayed enabled. Type 0 recovered automatically after s2idle and deep sleep. A DisplayPort monitor without a repeater held both request types before and after the change.

The reported trial covered the tested HDMI repeater and DisplayPort path. Legacy downstream devices and other Mac families were outside this run.

[J616s contributor report](https://github.com/aurora-silicon/linux/pull/5585)

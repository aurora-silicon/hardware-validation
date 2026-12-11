# J473 USB-C HDCP comparison with Linux #5585 and #5526

The J473 owner compared the display module carrying #5585 and #5526 on Edge `3ab95c81` against saved `a83e69cc`. The MSI MPG 325CQRXF was connected on USB-C DP-2 and the Acer QG270 was connected over HDMI.

All five MSI Type 0 and Type 1 requests reached Enabled in 1.1–2.4 seconds with the module. One of five reached Enabled within eight seconds on the saved kernel. The MSI reached Enabled after both s2idle cycles on each arm. The Acer stayed at Desired with error `-125` throughout. Both displays remained connected and all four s2idle cycles passed, with no warnings, oopses or firmware crashes. The owner restored `a83e69cc` and verified both displays connected and zero failed units at 15:53 AEDT.

The comparison changes the kernel and includes both PRs. The MSI is a direct receiver. The 2.2-only repeater case is covered by the separate J616s row, and deep sleep on this fixture remains unmeasured.

An independent settled-system check at 15:59 AEDT confirmed saved Linux `a83e69cc592b`, GRUB boot success, an empty next-boot entry, SELinux enforcing, zero failed units and both native displays connected and enabled.

[Owner's USB-C and HDMI report](https://github.com/aurora-silicon/linux/pull/5585#issuecomment-7610295186) · [J616s repeater receipt](../j616s/20261211-linux5585-hdmi-hdcp.md)

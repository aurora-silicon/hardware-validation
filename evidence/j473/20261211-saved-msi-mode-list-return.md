# J473 saved-mode list after GX one-shot return

Before the GX trial, Mutter listed 346 modes for the attached MSI USB-C display, including 2560×1440 at 280.001 Hz. After J473 returned to the same saved Edge `a83e69cc592b` with firmware 27.2, four polls listed 314 modes with a maximum of 2560×1440 at 164.998 Hz. The display remained active at 2560×1440 at 143.999 Hz and its 384-byte EDID was unchanged. The attached Acer HDMI display remained at 1920×1080 at 180.002 Hz.

The saved-return readback confirmed both displays enabled with zero failed units. This comparison establishes the reduced advertised mode list after the reboot. Full-rate display and physical reconnect checks remain due on the guarded Combo39 trial.

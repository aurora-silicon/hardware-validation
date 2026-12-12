# J714s HDMI on the Boot 18 integration kernel

The [Linux #5666 hardware report](https://github.com/aurora-silicon/linux/pull/5666#issuecomment-7630542787) covers a 14-inch M5 Pro MacBook Pro (J714s, T6050). The operator booted `7.3.0-j714s-b18+` based on `6e5bab1b5b08` with 22 PR heads, including `3d5bb1b74200` for this change. The system reported zero failed units.

With only the HDMI PHY enabled, the display crossbar timed out with error -110. With both the PHY and the mux enabled in the local Stage 2 device tree, dcpext0 probed without repeated deferrals and ALSA registered Apple HDMI/DisplayPort with ID HDMI. Hotplug worked on an LG G5. The four-lane link ran at 8.1 Gb/s per lane without DSC. The advertised modes included 2560×1440 at 144 Hz and 4096×2160 at 120 Hz.

The system recovered from refused deep sleep with the cable attached and with it removed. Successful entry into deep sleep remains unverified. This result applies to the earlier integration kernel. The later merge at `ce196dc5630a` still needs hardware validation.

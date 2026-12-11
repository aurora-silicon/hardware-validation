# J714s HDMI jack state across unplug and s2idle

On J714s with firmware 27.2, the contributor tested the Linux #5705 patch in a B18 stack using the aura #796 loader. HDMI-A-1 connected with its audio jack active at boot. Unplugging cleared the connector and jack state. During the subsequent unplugged suspend-to-idle cycle, the connector remained disconnected after resume and the HDMI and both USB-C DP audio jacks stayed off. The contributor reported the HDMI jack previously reappeared after the same unplugged cycle. [Contributor's stacked trial](https://github.com/aurora-silicon/linux/pull/5705#issuecomment-7632562671)

This trial covers unplugged resume on the reported stack. The report does not pin a tested source SHA or exercise a connected sink whose link training fails.

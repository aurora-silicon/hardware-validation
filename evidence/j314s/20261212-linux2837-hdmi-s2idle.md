# J314s HDMI boot and s2idle on Linux #2837

The contributor tested source `3d22865f9a1b` on J314s with an HDMI monitor attached. Three of three boots and six of six suspend-to-idle wakes completed with the display active. The logs showed zero kernel splats and zero reported Apple DCP or HDMI errors or warnings. GitHub records the same tree for `3d22865f9a1b` and PR head `642954fae9f1`. [Contributor's J314s report](https://github.com/aurora-silicon/linux/pull/2837#issuecomment-7632837950)

The trial covers an attached HDMI monitor across boot and s2idle. Converter idle power, release timeout and HDMI or Type-C reconnection were outside that test.

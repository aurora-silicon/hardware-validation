# J700 display handoff and deep sleep on firmware 26.6.2

The [Aura #801 trial](https://github.com/aurora-silicon/aura/pull/801#issuecomment-7640257498) used a one-shot Stage 2 build from `3a4915566841c2d3b9981c50e9a56f19234fa824` on a MacBook Neo (J700). Fedora kernel `7.3.0-58.fc44.aurora.aarch64` and its device tree came from Linux `5c54ae5ad223`.

Both display controllers bound to appledrm. The external route remained enabled and both Type-C controllers enumerated before and after deep sleep. The internal panel held 2408 × 1506. Wayland vkcube presented 120 frames before sleep and another 120 after wake. The compositor stayed running.

The measured sleep interval was 19.97 seconds. Firmware and Linux each recorded one successful resume. No failed suspends, failed services or new display errors were reported. The run used normal handoff without an external monitor or a forced firmware refusal.

This result covers the earlier head only. It does not validate the later integration with Aura #800 at `721c2b171be4`.

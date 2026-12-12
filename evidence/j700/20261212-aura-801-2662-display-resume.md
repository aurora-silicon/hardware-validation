# J700 display handoff and deep sleep on firmware 26.6.2

## Earlier trial at 3a4915566841

The first version of the [Aura #801 report](https://github.com/aurora-silicon/aura/pull/801#issuecomment-7640257498) described a one-shot Stage 2 build from `3a4915566841c2d3b9981c50e9a56f19234fa824` on a MacBook Neo (J700). Fedora kernel `7.3.0-58.fc44.aurora.aarch64` and its device tree came from Linux `5c54ae5ad223`.

Both display controllers bound to appledrm. The external route remained enabled and both Type-C controllers enumerated before and after deep sleep. The internal panel held 2408 × 1506. Wayland vkcube presented 120 frames before sleep and another 120 after wake. The compositor stayed running.

The measured sleep interval was 19.97 seconds. Firmware and Linux each recorded one successful resume. No failed suspends, failed services or new display errors were reported. The run used normal handoff without an external monitor or a forced firmware refusal.

## Repeat after integration with Aura #800

The contributor [updated the report](https://github.com/aurora-silicon/aura/pull/801#issuecomment-7640257498) with a separate one-shot release Stage 2 trial at `721c2b171be4ff47ec445f820050b8d142973cef`. The reported Stage 2 SHA-256 was `bf69392fc4dd9fbf203040c26ee2b1f8b26746767edcfac16b3c367372d1fd5a`. The kernel and device tree still used Fedora -58 and Linux `5c54ae5ad223`.

Both DCPs bound, both Type-C controllers enumerated across deep sleep and the internal display stayed at 2408 × 1506. Wayland vkcube presented 120 frames on each side of sleep. KWin and Xwayland stayed up. The boottime and monotonic clocks gave 19.906 seconds asleep for a 20-second RTC alarm. Firmware and Linux each recorded a successful resume with zero failed suspends. The contributor reported no failed units, kernel errors or new display diagnostics.

The repeat exercised normal handoff. The external route remained enabled without a monitor attached. Only the host tests exercised refusal.

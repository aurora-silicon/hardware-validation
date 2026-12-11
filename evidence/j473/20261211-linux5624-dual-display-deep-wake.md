# J473 dual-display retraining after deep wake

With both the MSI USB-C display and Acer HDMI display attached on firmware 27.2, J473 logged display swap timeouts and retraining after both saved `a83e69cc592b` deep sleeps and the single `84c0668c037f` Edge deep sleep with the #5616 display test module. The lab observed about five seconds to resume and about seven further seconds of retraining diagnostics. By 25 seconds after wake both connectors reported connected, enabled and on.

The single Edge s2idle control reported no retraining diagnostics. The owner verified the saved kernel after the trial. Visible blackout duration and one-monitor controls remain open.

[J473 comparison and follow-up](https://github.com/aurora-silicon/linux/issues/5624)

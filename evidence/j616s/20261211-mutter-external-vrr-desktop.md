# J616s Mutter external VRR desktop pacing

The Fedora 45 Mutter overlay ran on the saved Edge kernel `876e1144deec` with a Samsung S90F in 4K144 mode. The owner reported VRR enabled on the desktop and across ten fullscreen transitions, with zero mode sets during those transitions and one mode set per explicit user change. The idle desktop reached 144.0 Hz, including after display blanking and s2idle.

The busy desktop fell to 115–130 Hz in this trial. One PQ idle sample also recorded 249 of 664 intervals off the 144 Hz grid. The owner removed the overlay and released J616s, with a corrected build pending retest. The full desktop-at-maximum-refresh criterion remains open.

[Transition and pacing tracker](https://github.com/aurora-silicon/linux/issues/5310) · [Fedora 45 Mutter RPM](https://github.com/aurora-silicon/fedora-aurora/actions/runs/48705458142/artifacts/16483642934)

## Second J616s trial

At 15:21 AEDT HDMI-HDR-TRACE reported 143.8 Hz under desktop load, on the selected refresh grid. The idle repeat settled at about 108 Hz when the frame clock skipped a cycle. At 15:22 AEDT the owner removed the overlay and released J616s without rebooting. Desktop pacing remains partial. The next Fedora 44 and 45 packages at `e3de7b515d6b` need a native repeat of the idle, busy and fullscreen measurements.

[Second trial and follow-up](https://github.com/aurora-silicon/linux/issues/5310#issuecomment-7604889369) · [Next package build](https://github.com/aurora-silicon/fedora-aurora/actions/runs/48712753678)

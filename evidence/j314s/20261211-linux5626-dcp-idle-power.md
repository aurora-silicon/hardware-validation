# J314s display idle and power comparison for Linux #5626

The contributor compared exact `f0402a7cf9b5ca95473cdb22c055c6b6a4756cea` with base `5eb7f282a18a` on the same J314s M1 Pro, with two boots per arm in interleaved order. Mean system power in this sample was about 0.17 W lower with the screen on and 0.16 W lower with it off.

The idle PMP withdrawal appeared on both candidate boots and after all eight panel-off cycles. The panel returned on all four checked cycles on the first candidate boot. Both candidate boots passed all six s2idle cycles in total. The connected HDMI pipe stayed enabled and did not withdraw its request. The candidate counters recorded zero failed withdrawals and zero re-assertions. One microphone signal check failed on the first candidate boot and passed on the second and both base boots.

Deep sleep, hibernation and connector hotplug remain open. This power comparison reflects one machine and two boots per arm.

[Exact J314s hardware report](https://github.com/aurora-silicon/linux/pull/5626)

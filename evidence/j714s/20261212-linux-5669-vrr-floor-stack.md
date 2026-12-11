# Linux #5669 VRR floor on J714s Boot #18

The contributor booted J714s (M5 Pro) on `7.3.0-j714s-b18+`. The kernel combined 22 open PR heads unchanged on `6e5bab1b5b08`, including Linux #5669 at `2412aefe44e4`. A local DTB enabled the HDMI PHY and crossbar. The run reported zero failed units.

On the LG G5 at 2560 × 1440 and 144 Hz, setting the floor to 72 Hz produced a firmware adaptive-sync range of 72–143 Hz. Clearing it restored 40–143 Hz, and reapplying it restored 72–143 Hz. Switching Hyprland to 120 Hz retained a 72 Hz floor and produced 72–119 Hz.

After about six mode changes and VRR toggles in 40 seconds, the TV lost signal once while the driver reported link up. A DPMS cycle did not restore the signal. A cable replug did. The event was not reproduced and its cause remains unconfirmed.

This receipt applies to the measured stacked boot. The maintainer has requested a comparison with #5647 alone using the same toggle sequence and a second-generation regression result. [Contributor report](https://github.com/aurora-silicon/linux/pull/5669#issuecomment-7630544329) · [Maintainer follow-up](https://github.com/aurora-silicon/linux/pull/5669#pullrequestreview-6308234603)

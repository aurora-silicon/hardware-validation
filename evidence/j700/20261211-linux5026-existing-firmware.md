# J700 existing-firmware GPU check for Linux #5026

The operator tested exact Linux candidate `225b9bfa6a028c6eea898aff81fe7daf4d9c00bb` on J700 (MacBook Neo) with firmware 26.6.2. GPU load passed before and after 2/2 s2idle cycles and 1/1 deep-sleep cycle, with zero reported GPU faults.

This covers the existing firmware on J700. A J700 GPU boot on firmware 27.2 was still pending.

[J700 contributor report](https://github.com/aurora-silicon/linux/pull/5026)

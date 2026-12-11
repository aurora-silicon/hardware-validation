# GTX 1080 thermal target comparison for Linux #5618

The contributor ran a GP104 GTX 1080 eGPU on an x86 host. The candidate module used the same `gp100.c` as reviewed Linux `3c3494b37fe08ba16a7fb87d21d4eb1b45e29b78`. The old module used the earlier thermal policy. The two ten-minute compute runs used one boot, and the reported averages cover the last five minutes of each run.

Mean core clock rose from about 1,645 to 1,677 MHz and the reported compute throughput increased about 1.6%. Mean temperature rose from 78.7 to 81.9 °C, with peaks of 80 and 83 °C. Fan speed averaged 1,582 and 1,675 RPM. The contributor observed zero faults and restored the stock module.

The comparison uses one run per arm and one card. The fail-safe threshold was outside the observed range. Native Apple host controls remain open.

[Contributor test and scope](https://github.com/aurora-silicon/linux/pull/5618)

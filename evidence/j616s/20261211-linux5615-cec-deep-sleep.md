# J616s HDMI CEC service reopen after deep sleep

J616s with HDMI attached logged two CEC service-open errors after each of two deep sleeps on saved Edge `5ad369613e0a` and after each of two on matched-DTB one-shot kernel `7ec74e9b1544`. Thus each kernel logged four errors. The picture returned each time. Three s2idle cycles were clean for this error. The lab returned the machine to the saved kernel.

The test did not check CEC device functionality after resume or isolate the first affected commit.

[J616s kernel comparison](https://github.com/aurora-silicon/linux/issues/5615)

# J616s HDMI CEC service reopen after deep sleep

J616s with HDMI attached logged two CEC service-open errors after each of two deep sleeps on saved Edge `5ad369613e0a` and after each of two on matched-DTB one-shot kernel `7ec74e9b1544`. Thus each kernel logged four errors. The picture returned each time. Three s2idle cycles were clean for this error. The lab returned the machine to the saved kernel.

The test did not check CEC device functionality after resume or isolate the first affected commit.

[J616s kernel comparison](https://github.com/aurora-silicon/linux/issues/5615)

## CEC functionality follow-up

On J616s with a Samsung S90F attached over HDMI, the TV answered CEC after both deep sleeps on Edge `84c0668c037f` and the adapter kept its addresses. The kernel logged four service-open warnings across those two cycles. On saved `876e1144deec`, CEC likewise responded after both deep sleeps and the warning did not appear. The owner verified the return to the saved kernel after the Edge trial.

The owner observed the replacement CEC service open after the warning sequence. Linux #5616 changes the logging level for the old service's `-ENODEV` response. These baseline results preceded the change.

[Owner functionality comparison](https://github.com/aurora-silicon/linux/pull/5616)

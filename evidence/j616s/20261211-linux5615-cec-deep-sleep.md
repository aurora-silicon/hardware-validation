# J616s HDMI CEC service reopen after deep sleep

J616s with HDMI attached logged two CEC service-open errors after each of two deep sleeps on saved Edge `5ad369613e0a` and after each of two on matched-DTB one-shot kernel `7ec74e9b1544`. Thus each kernel logged four errors. The picture returned each time. Three s2idle cycles were clean for this error. The lab returned the machine to the saved kernel.

The test did not check CEC device functionality after resume or isolate the first affected commit.

[J616s kernel comparison](https://github.com/aurora-silicon/linux/issues/5615)

## CEC functionality follow-up

On J616s with a Samsung S90F attached over HDMI, the TV answered CEC after both deep sleeps on Edge `84c0668c037f` and the adapter kept its addresses. The kernel logged four service-open warnings across those two cycles. On saved `876e1144deec`, CEC likewise responded after both deep sleeps and the warning did not appear. The owner verified the return to the saved kernel after the Edge trial.

The owner observed the replacement CEC service open after the warning sequence. Linux #5616 changes the logging level for the old service's `-ENODEV` response. These baseline results preceded the change.

[Owner functionality comparison](https://github.com/aurora-silicon/linux/pull/5616)

## Linux #5616 candidate

The owner checked the build ID of the display module compiled from Edge `84c0668c037f` plus `3f50289abfd08c411b91d9a91471f5e64ccce9a4`. On the same J616s and Samsung HDMI sink, both arms logged four service-open events over two deep sleeps. The baseline emitted warnings and the candidate emitted debug messages.

Both arms retained `/dev/cec0` addresses and received TV replies in all three wake checks. A CEC check one second after deep wake received no reply on either build. The TV replied in the later sample at about 13 seconds, and s2idle replies were immediate. The owner reported no suspend failures and verified the saved boot afterward.

[Candidate hardware comparison](https://github.com/aurora-silicon/linux/pull/5616#issuecomment-7612288186)

## Peer fixture checks

J473 booted the change and returned to its saved kernel. The owner recorded the absence of `cec-ctl`, so the trial supplies boot coverage. On stock J516s, the Apple DCP adapter exposed physical address `1.0.0.0`. Its Dell S2725QC returned zero replies in three polls to the TV address. The owner cleared the temporary logical address afterward.

The requested exact K114s HDMI deep-sleep check remains open. It needs a sink that replies to a CEC query on the baseline.

[J473 boot receipt](https://github.com/aurora-silicon/linux/pull/5616#issuecomment-7613148939) · [J516s stock sink check](https://github.com/aurora-silicon/linux/pull/5616#issuecomment-7613154951)

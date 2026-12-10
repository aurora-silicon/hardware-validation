# Linux #5551 cache ownership across sleep on J516s

The contributor tested J516s (M3 Pro, T6030) with trial kernel `7.3.0-mslc1` and its matching DTB through a one-shot boot. The reported source included Linux #5551 at `9250beafb35c3108781f0f37e75664ff3eeee578` alongside #5534 and #5539. The MCC driver bound on boot and the system-level cache was enabled on all six planes. [J516s hardware report](https://github.com/aurora-silicon/linux/pull/5551#issuecomment-7597188793)

Three s2idle and 20 deep-sleep cycles completed. The cache was enabled after every wake and after a subsequent reboot. The operator reported no MCC warnings, kernel oopses or firmware crashes in the completed run. Vulkan API smoke passed 8/8 before and after sleep. Before sleep, basic compute passed 79 cases with two unsupported. After sleep, vkcube rendered 300 frames successfully.

An earlier full run also completed 23/23 wake cycles. Another run stopped after 11 successful cycles when a monitoring timer reset the machine. Forced dark wakes and a peer check on the shared T8132 path remain outside the reported runs. [Verification and scope](https://github.com/aurora-silicon/linux/pull/5551)

The contributor carried this hardware result forward to `4e7de71acc482a0d458637391f5e85354fb60bdf`. The two added commits change only the MCC KUnit test, its configuration and CI selection. The Mac trial ran on `9250beafb35c`. [Carried-forward hardware row](https://github.com/aurora-silicon/linux/pull/5551#issuecomment-7598138303)

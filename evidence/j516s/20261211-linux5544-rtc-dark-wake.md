# Linux #5544 deep sleep and RTC wake on J516s

J516s (M3 Pro, T6030) ran a combined `7.3.0-m5541s` kernel on firmware 27.2 with aura Stage 2 `1.0.0b20-g10f2289c` and HDMI through dcpext0. The tester reports base `9305301a4961` with #5541 at `ebbc83d4` and #5544 at `82839f5f2f8ebef4347d8e727a23ace9af8a52a3`. [J516s hardware report](https://github.com/aurora-silicon/linux/pull/5544#issuecomment-7597499385)

All six deep-sleep cycles reached a full RTC wake. In three forced USB-C dark-wake cycles, the Mac re-entered deep sleep before the RTC fired. The other three cycles were plain deep sleeps. The panel and external HDMI display recovered after every cycle. Wi-Fi, NVMe write and sync, input and the Vulkan API smoke test passed. Both DCPs restarted warm and the tester found no dcpext0 crash lines.

The RTC alarm fired after sleep re-entry had completed in every forced cycle. An alarm during re-entry remains covered by the reported host and KUnit tests. The dock-dark J773g comparison remains open. [Coverage and outstanding work](https://github.com/aurora-silicon/linux/pull/5544)

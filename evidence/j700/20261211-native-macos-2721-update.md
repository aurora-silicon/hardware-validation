# J700 native macOS 27.2.1 update

On 2026-12-11, Software Update completed and Macintosh HD booted natively into macOS 27.2.1. Startup Disk showed the Aurora volumes still paired with 26.6.2. The owner then confirmed recoveryOS 27.2.1 build 26B131 and a successful OTA result.

The prior Linux FDT reported both system and stub firmware at 26.6.2. A plain default Linux boot after the update ran kernel `7.3.0-864126f1e305` with zero failed units. Its firmware readback reported system firmware `27.2`, iBoot1 `20457.41.3` and OS firmware `26.6.2`. The Aurora stub still awaits its own upgrade.

The follow-up on that boot passed two s2idle cycles and one deep-sleep cycle. The glmark2 score was 14,922 before sleep and 15,053 afterward. The owner reported zero GPU faults, zero kernel oops or warnings and zero failed units. The USB port connected to J615 logged 99 enable failures during the boot. The cause remains open.

[Previous Linux readback](20261210-stub-fw-kbd-notch-refresh.md) · [Update tracking](https://github.com/aurora-silicon/apfs/pull/90)

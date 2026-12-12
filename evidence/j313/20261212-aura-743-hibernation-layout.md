# J313 hibernation layout and available memory

[The contributor’s two stock-kernel boots](https://github.com/aurora-silicon/aura/pull/743#issuecomment-7536449275) used a 16 GiB M1 MacBook Air with OS firmware 13.5 and system firmware 27.2. Both used Aura ESP Stage 2 built from [a816afa2ebed](https://github.com/aurora-silicon/aura/pull/743) and kernel `7.3.0-11-1-ARCH` without the companion hibernation changes.

| Stage 2 configuration | Linux MemTotal | Layout in /chosen | Failed units | Kernel errors |
| --- | ---: | --- | ---: | ---: |
| Production default | 15,763,568 kB | Present, device tree at `0x810000000` | 0 | 0 |
| `hib=0` control | 16,036,576 kB | Both properties absent | 0 | 0 |

The published range `[0x802078000, 0x814000000)` spans 287.53125 MiB. The control recovered 273,008 KiB (266.61 MiB) of usable memory. The range size and the difference in available memory measure different quantities.

The [separate cold resume trials](https://github.com/aurora-silicon/aura/pull/743) used Aura `acf5f9cb388e` and [Linux e2fa9b08f527](https://github.com/aurora-silicon/linux/pull/5229). The contributor reported four reboot cycles of 24–26 seconds and one power-off cycle with a power-button wake. Device restore took 92–105 ms. Five intervening s2idle cycles kept the desktop session alive with zero kernel errors.

Only the first two boots used the exact Aura PR head. The cold resume trials used a different build. Coverage is limited to one 16 GiB Air.

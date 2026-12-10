# J413 saved Edge and ISP 27.2.0 qualification

FLEET-CADENCE verified J413's promoted saved boot at Linux `876e1144deec58be2475d80f902029c0c0432b1a`, Aura `dev-9616d5cd02a5` and production Stage 2 `63b989e29cbb0eb6`. The saved GPU and Mesa smoke passed 3/3 and 2/2 respectively. The Apple PMU RTC woke the saved boot from a 21-second s2idle cycle. The internal display and Wi-Fi remained available, and the machine was released with no failed units.

CAMERA-CAL checked the same saved boot after the owner handback. ISP firmware and compatibility both reported 27.2.0. The camera delivered 12/12 NV12 buffers to a null sink. The journal recorded a 15×15 8-bit module grid, one module NVM shading preparation and one acknowledged tuning upload. No frames were retained. The separate owner trial passed 80/80 buffers over three deep sleep cycles with zero ISP DART faults or boot errors.

Saved evidence is retained in `traces/boot/20261211-fleet-promote/j413-p2000-876e1144` and `traces/camera/20261127-cal/20261211-j413-876e1144-saved-camera.txt`. [Exact Edge release](https://github.com/aurora-silicon/linux/releases/tag/aurora-edge-20261210-2000)

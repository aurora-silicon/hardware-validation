# J615 saved Edge and ISP 27.2.0 qualification

FLEET-CADENCE verified J615's promoted production boot with Linux `876e1144deec58be2475d80f902029c0c0432b1a`, Aura `dev-9616d5cd02a5` and Stage 2 `7f9ed091`. Saved GPU smoke passed 3/3, Mesa smoke passed 2/2, and the Apple PMU RTC s2idle check passed. The owner verified the saved boot and released J615.

CAMERA-CAL then confirmed that the saved boot reported ISP firmware and compatibility 27.2.0. The driver reported a 15×15 8-bit module grid, one NVM shading preparation and one acknowledged tuning upload during a count-only run. The camera delivered 12/12 NV12 buffers to a null sink. The same boot remained active, zero units were failed, and both aliases were released.

Lab evidence is retained in `traces/boot/20261211-fleet-promote/j615-p2000-876e1144` and `traces/camera/20261127-cal/20261211-j615-876e1144-saved-camera.txt`. [Exact Edge release](https://github.com/aurora-silicon/linux/releases/tag/aurora-edge-20261210-2000)

# A18 Pro series

[Back to the board](../README.md) · [All features](../Features.md)

✅ working · ⚠️ partial · ❌ not working (links to its issue) · ⬜ untested · ➖ not applicable (this Mac lacks the hardware). Click a mark for the receipt.

| Feature | MacBook Neo<br>`j700` T8140 |
|---|---|
| Boot to desktop (default cmdline) | [✅](https://github.com/aurora-silicon/fedora-aurora/pull/429#issuecomment-7434900017) |
| On the 27.2 stub (stub + system firmware upgraded) | [⚠️](https://github.com/aurora-silicon/aurora-installer/pull/238) |
| Internal display + brightness | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync.log) |
| External display (USB-C/TB/HDMI) | ⬜ |
| Audio over HDMI / DisplayPort (incl. multichannel) | ⬜ |
| GPU full clocks + GL/Vulkan | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync.log) |
| GPU hardware ray tracing + mesh shading (Vulkan ray query / mesh shader) | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync.log) |
| Speakers (speakerguardd v2) | ⬜ |
| Headphone jack | ⬜ |
| Microphones (HQ default, LP hidden) | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync.log) |
| Mic hardware disconnect on lid close (capture recovers on open) | ⬜ |
| Camera | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync.log) |
| Wi-Fi | [✅](https://github.com/aurora-silicon/fedora-aurora/pull/429#issuecomment-7434900017) |
| Wi-Fi 6 GHz band (Wi-Fi 6E / 7) | ⬜ |
| Bluetooth | [✅](https://github.com/aurora-silicon/fedora-aurora/pull/429#issuecomment-7434900017) |
| Keyboard, trackpad, Force Touch | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261204-checks.log) |
| Touch ID, built-in sensor (enrol + unlock + sudo) | ⬜ |
| Touch ID on an external Magic Keyboard with Touch ID | ⬜ |
| Touch ID disabled while the lid is closed (clamshell; re-enabled on open) | ⬜ |
| Secure Enclave: mailbox, secure storage, TRNG | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync.log) |
| SMC: sensors/thermals, fans, AC adapter, lid + power button, RTC wake | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync.log) |
| SMC battery + charging (incl. charge limit) | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync.log) |
| USB-C power delivery: charge from any USB-C port, fast charge, power to devices | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync.log) |
| Power profiles (low power / balanced / performance, macOS-like budgets) | [⚠️](https://github.com/aurora-silicon/fedora-aurora/issues/631) |
| CPU frequency scaling (all clusters reach max, idle down) | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync.log) |
| CPU idle states (deep idle, residency) | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync.log) |
| CPU performance counters (perf on every core type) | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync.log) |
| Sleep (s2idle) + wake | [✅](https://github.com/aurora-silicon/linux/pull/2712#issuecomment-7433030734) |
| Deep sleep (SoC off) + wake | ⬜ |
| Reboot, power off, watchdog | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync.log) |
| Boot NVRAM: set startup disk, reboot to macOS / recovery | ⬜ |
| Internal NVMe storage (ANS): throughput, TRIM, flush across sleep | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync.log) |
| Neural Engine | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync-2.log) |
| Video decode (AVD: H.264/HEVC/VP9; AV1 on its own row) | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync.log) |
| AV1 hardware decode (M3 / A18 Pro and later) | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync.log) |
| Video encode (AVE: H.264/HEVC) + MCTF pre-filter | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync-2.log) |
| JPEG encode + decode (hardware) | [⚠️](https://github.com/aurora-silicon/linux/issues/4101) |
| ProRes encode + decode (hardware) | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync-2.log) |
| Hardware scaler / colour converter (M2M) | [⚠️](https://github.com/aurora-silicon/linux/issues/4318) |
| USB-C data, USB4/Thunderbolt | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync-2.log) |
| AOP sensors (ambient light / TrueTone, lid angle, accel/gyro) | [⚠️](https://github.com/aurora-silicon/linux/issues/4110) |
| Camera privacy indicator LED | ⬜ |
| Hardware AES crypto engine (apple-aes) | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync.log) |
| NFC (Stockholm SPMI) | ➖ |
| CPU identification (CPU-X, the Linux CPU-Z): cores, clusters, max clocks | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j700/20261205-board-sync.log) |
| Geekbench 6 CPU (single / multi) | [✅](https://browser.geekbench.com/v6/cpu/19558775) |
| Geekbench 6 GPU (Vulkan + OpenCL) | [⚠️](https://browser.geekbench.com/v6/compute/7003192) |

28 of 46 applicable cells working (1 not applicable).

## Not working / partial

- ⚠️ **j700** On the 27.2 stub (stub + system firmware upgraded): stub + system fw 26.6.2; revive pending (DFU host role fix) (https://github.com/aurora-silicon/aurora-installer/pull/238)
- ⚠️ **j700** Power profiles (low power / balanced / performance, macOS-like budgets): apple-clpc platform-profile caps P-cluster 4.04 -> 3.14 GHz when written directly to /sys/class/platform-profile/platform-profile-0/profile, but tuned-ppd D-Bus switches leave platform-profile at balanced while aurora-power-budget steps aside (no /sys/firmware/acpi/platform_profile); CLPC also reports power -1 mW (https://github.com/aurora-silicon/fedora-aurora/issues/631)
- ⚠️ **j700** JPEG encode + decode (hardware): hardware JPEG encode (v4l2jpegenc) rc 0, valid 640x360 MJPEG; both apple-jpeg nodes are encoders, no hardware decode (linux#4101) (https://github.com/aurora-silicon/linux/issues/4101)
- ⚠️ **j700** Hardware scaler / colour converter (M2M): EDGE re-test: hardware downscale correct (40.2 dB vs lanczos, v4l2video14convert works); generic v4l2convert grabs apple-ave-mctf (linux#4318) (https://github.com/aurora-silicon/linux/issues/4318)
- ⚠️ **j700** AOP sensors (ambient light / TrueTone, lid angle, accel/gyro): aop-sensors-als in_illuminance_input live (47.7 lux); no accel/gyro/lid-angle devices exposed (https://github.com/aurora-silicon/linux/issues/4110)
- ⚠️ **j700** Geekbench 6 GPU (Vulkan + OpenCL): GB 6.7.1 Vulkan PASS on Borealis G17P B1 (Mesa d4ad4a4dce, Metal ref 31172 / 6988004); no OpenCL ICD installed on default image (https://browser.geekbench.com/v6/compute/7003192)


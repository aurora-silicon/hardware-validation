# Mac Studio

[Back to the board](../README.md) · [All features](../Features.md)

✅ working · ⚠️ partial · ❌ not working (links to its issue) · ⬜ untested · ➖ not applicable (this Mac lacks the hardware). Click a mark for the receipt.

| Feature | Mac Studio M1 Max<br>`j375c` T6001 | Mac Studio M1 Ultra<br>`j375d` T6002 | Mac Studio M2 Max<br>`j475c` T6021 | Mac Studio M2 Ultra<br>`j475d` T6022 | Mac Studio M3 Ultra<br>`j575d` T6032 | Mac Studio M4 Max<br>`j575c` T6041 | Mac Studio M5 Max<br>`j775c` T6050 | Mac Studio M5 Ultra<br>`j775d` T6050 |
|---|---|---|---|---|---|---|---|---|
| Boot to desktop (default cmdline) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/linux/pull/4361#issuecomment-7425973448) | ⬜ |
| On the 27.2 stub (stub + system firmware upgraded) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| External display (USB-C/TB/HDMI) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/linux/pull/3682#issuecomment-7326725139) | ⬜ |
| Multiple external displays at Apple's maximum count (2 / 3 / 4 / 5 / 8 at once) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| HDMI port: native output (mode set, hot-plug) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/linux/pull/3682#issuecomment-7326725139) | ⬜ |
| HDMI 8K 60 Hz / 4K 240 Hz / VRR (48 Gbps HDMI 2.1) | ➖ | ➖ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| Audio over HDMI / DisplayPort (incl. multichannel) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| GPU full clocks + GL/Vulkan | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/linux/pull/4366) | ⬜ |
| GPU hardware ray tracing + mesh shading (Vulkan ray query / mesh shader) | ➖ | ➖ | ➖ | ➖ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/linux/pull/4366) | ⬜ |
| GPU Neural Accelerators (per-core matrix units, compute) | ➖ | ➖ | ➖ | ➖ | ➖ | ➖ | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j775c/20261204-checks.log) | ⬜ |
| Speakers (speakerguardd v2) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| Headphone jack | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/linux/pull/3848) | ⬜ |
| High-impedance headphones (auto 1.25 / 3 V RMS output) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| Wi-Fi | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j775c/20261204-checks.log) | ⬜ |
| Wi-Fi 6 GHz band (Wi-Fi 6E / 7) | ➖ | ➖ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| Wi-Fi 7 (320 MHz, MLO) on Apple N1 | ➖ | ➖ | ➖ | ➖ | ➖ | ➖ | ⬜ | ⬜ |
| Bluetooth | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j775c/20261204-checks.log) | ⬜ |
| Thread radio (802.15.4) on Apple N1 | ➖ | ➖ | ➖ | ➖ | ➖ | ➖ | ⬜ | ⬜ |
| Keyboard, trackpad, Force Touch | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| Touch ID on an external Magic Keyboard with Touch ID | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| Secure Enclave: mailbox, secure storage, TRNG | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| SMC: sensors/thermals, fans, AC adapter, lid + power button, RTC wake | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j775c/20261204-checks.log) | ⬜ |
| USB-C power delivery: charge from any USB-C port, fast charge, power to devices | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| Power profiles (low power / balanced / performance, macOS-like budgets) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/linux/pull/4374#issuecomment-7431026628) | ⬜ |
| CPU frequency scaling (all clusters reach max, idle down) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/linux/pull/3853#issuecomment-7330907744) | ⬜ |
| CPU idle states (deep idle, residency) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j775c/20261204-checks.log) | ⬜ |
| CPU performance counters (perf on every core type) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j775c/20261204-checks.log) | ⬜ |
| Arm SME matrix unit (M4 and later) | ➖ | ➖ | ➖ | ➖ | ➖ | ⬜ | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j775c/20261204-checks.log) | ⬜ |
| Memory tagging (EMTE / Memory Integrity Enforcement, M5 and later) | ➖ | ➖ | ➖ | ➖ | ➖ | ➖ | [✅](https://github.com/aurora-silicon/linux/pull/4361#issuecomment-7425973448) | ⬜ |
| Sleep (s2idle) + wake | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/linux/pull/4361#issuecomment-7425973448) | ⬜ |
| Deep sleep (SoC off) + wake | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| Reboot, power off, watchdog | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j775c/20261204-checks.log) | ⬜ |
| Boot NVRAM: set startup disk, reboot to macOS / recovery | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j775c/20261204-checks.log) | ⬜ |
| Internal NVMe storage (ANS): throughput, TRIM, flush across sleep | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j775c/20261204-checks.log) | ⬜ |
| Neural Engine | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/linux/pull/4361#issuecomment-7425973448) | ⬜ |
| Video decode (AVD: H.264/HEVC/VP9; AV1 on its own row) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/linux/pull/3832) | ⬜ |
| AV1 hardware decode (M3 / A18 Pro and later) | ➖ | ➖ | ➖ | ➖ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j775c/20261204-checks.log) | ⬜ |
| Video encode (AVE: H.264/HEVC) + MCTF pre-filter | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/linux/pull/3837) | ⬜ |
| JPEG encode + decode (hardware) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/linux/pull/3832) | ⬜ |
| ProRes encode + decode (hardware) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/linux/pull/3832) | ⬜ |
| Hardware scaler / colour converter (M2M) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/linux/pull/4376) | ⬜ |
| USB-C data, USB4/Thunderbolt | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/linux/pull/4267) | ⬜ |
| Thunderbolt / USB4 PCIe tunnelling (docks, NVMe enclosures) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| Thunderbolt/USB4 tunnelled displays (DP over TB docks / eGPU passthrough) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| Thunderbolt 5 (80 Gb/s, 120 Gb/s Bandwidth Boost) | ➖ | ➖ | ➖ | ➖ | ⬜ | ⬜ | ⬜ | ⬜ |
| USB-A ports | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j775c/20261204-checks.log) | ⬜ |
| HDMI-CEC (/dev/cec0) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| SDXC card reader | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| Wired Ethernet (1 / 2.5 / 10 GbE) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j775c/20261204-checks.log) | ⬜ |
| Wake on LAN (wake from sleep by magic packet) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| Hardware AES crypto engine (apple-aes) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ |
| NFC (Stockholm SPMI) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ➖ | ⬜ |
| CPU identification (CPU-X, the Linux CPU-Z): cores, clusters, max clocks | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j775c/20261204-checks.log) | ⬜ |
| Geekbench 6 CPU (single / multi) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://browser.geekbench.com/v6/cpu/19558526) | ⬜ |
| Geekbench 6 GPU (Vulkan + OpenCL) | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | ⬜ | [✅](https://browser.geekbench.com/v6/compute/7003351) | ⬜ |

33 of 394 applicable cells working (1 not applicable).


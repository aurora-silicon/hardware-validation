# J815 (MacBook Air 15" M5, T8142) — DT parity, device validation, and in-place hibernation evidence

**Date:** 2026-12-21  
**Board:** `apple,j815` (MacBook Air 15" M5, T8142, G17G C0, 10-core CPU: 4 P-cores + 6 E-cores, 10-core GPU, 32 GiB RAM)  
**Tester:** `m0d16l14n1`

## Stack

- **Kernel (DT parity + device validation, boot `130afba4`):** `aurora-silicon/linux` PR [#7248](https://github.com/aurora-silicon/linux/pull/7248) exact head `90c4a208ce5f` on top of `main` `11314ee92f58` (`7.3.0-aurora-j815-dev`, ARM64, LLVM, Rust).
- **Kernel (in-place GPU cold hibernation run, boot `cd831a0f`):** `aurora-silicon/linux` PR [#4187](https://github.com/aurora-silicon/linux/pull/4187) exact head `0ae556ef1274` (`7.3.0-aurora-j815-dev`).
- **Loader:** Aura Stage 2 `1.0.0b23-9-g1a73c44b`, stub and system firmware 27.2.
- **Userspace:** Arch Linux ARM, KDE Plasma Wayland (`kwin_wayland`), Borealis (Mesa 27.0.0-devel `e5f57251ff`), `speakerguardd-v2` active (audio enabled).
- **Command line:** adds `user4k=on pcie_aspm=off` and swap-file `resume=` / `resume_offset=` for hibernation (not the default install command line; noted on every row).
- **Regression line:** 0 oops/BUG/Call trace, 0 failed systemd units, 0 DART TLB timeouts, 0 kwin framebuffer failures, 0 new kernel errors (SELinux disabled on host).

## 1. J815 DT parity & SMC / thermal validation (`90c4a208ce5f`, boot `130afba4`)

- **DCPEXT0/1 PMP report wiring:** `apple-pmp-report 3803c0000.pmp-report: PMP running (status 0x1), requests 0x30000`; both `506e00000.dcp` and `3aae00000.dcp` log `PMP acknowledged the display request`.
- **SMC hwmon rails (`hwmon1`, `macsmc_hwmon`):** 59/59 temperature channels (`23.7–38.2 °C`), 34/34 voltage channels (`0.555–19.872 V`), 27/27 current channels (`0–786 mA`), and 41/41 power channels (`0–12.15 W` idle), with 0 read errors (`bad=0`). All 6 `tas2764` amps (`hwmon10..15`), `macsmc_battery` (`hwmon8`), `macsmc_ac` (`hwmon9`), `apple_aon_ptd` (`hwmon4`), and `nvme` (`hwmon3`, `32.85 °C`) also read cleanly.
- **CPU die thermal zones (`thermal_zone0..17`):** all 18 zones (`cpu-e0..e3-thermal`, `cpu-p0..p13-thermal`) present with `sustainable_power = 15000` mW and both cpufreq cooling devices bound (`cooling_device0` `cpufreq-cpu0` max=18, `cooling_device1` `cpufreq-cpu1` max=7).
- **20 s sustained 10-thread CPU load:**

| Sample | CPU die min..max (°C) | Cooling states | Total System Power (W) | PMU PP0b (W) | PMU PPSM (W) |
| --- | --- | --- | ---: | ---: | ---: |
| idle | 34.2 .. 36.2 | [0, 0] | 11.95 | 0.02 | 1.93 |
| t = 5 s | 67.2 .. 100.2 | [0, 0] | 47.13 | 17.58 | 28.11 |
| t = 10 s | 73.5 .. 101.4 | [0, 0] | 41.31 | 14.50 | 25.04 |
| t = 15 s | 76.3 .. 101.0 | [0, 0] | 39.46 | 13.26 | 23.29 |
| t = 20 s | 77.7 .. 102.2 | [0, 0] | 38.49 | 12.13 | 21.70 |
| +2 s cool | 64.1 .. 68.9 | [0, 0] | — | — | — |

Peak during load: die `102.2 °C`, `Total System Power 52.07 W`, `PMU PP0b 22.87 W`, `PMU PPSM 33.32 W`.

## 2. Media, CPU, security, storage, I/O, and sleep checks (`90c4a208ce5f`, boot `130afba4`)

- **AVD hardware video decode (`501080000.avd`, `/dev/video10`, GStreamer `v4l2codecs`):** every codec decoded 640×480 test streams bit-exact against ffmpeg software decode (`max_diff=0`, `Y_psnr=99.90 dB`):
  - H.264 (`v4l2slh264dec`): 30/30 frames, `avd_irqs = 30`.
  - HEVC (`v4l2slh265dec`): 30/30 frames, `avd_irqs = 30`.
  - VP9 (`v4l2slvp9dec`): 30/30 frames, `avd_irqs = 60`.
  - AV1 (`v4l2slav1dec`): 15/15 frames, `avd_irqs = 31`.
- **Hardware scaler / CSC (`305000000.scaler`, MSR23, `/dev/video17`):** GStreamer `v4l2convert` opened `'Apple scaler/CSC' (/dev/video17)` and scaled 15/15 640×480 NV12 frames to 320×240 NV12 (`1728000` bytes, `1705845` non-zero).
- **Arm SME (`sme`):** `AT_HWCAP2` exposes `SME=1`, `SME2=1` (`sme`, `sme2`, `sme2p1`; kernel reports 64-byte SVL); live userspace `rdsvl`/`smstart`/`zero {za}`/`smstop` verified `svl=64 bytes`.
- **Arm MTE (`mte`):** `1046832 KiB` `mte-tag-storage`, `AT_HWCAP2 MTE=1`, `prctl(PR_SET_TAGGED_ADDR_CTRL, PR_MTE_TCF_SYNC)` returned 0; `PROT_MTE` + `irg`/`stg` verified valid tagged read (`0x5a`) and synchronous tag-mismatch fault (`SIGSEGV`, `si_code=9 SEGV_MTESERR`).
- **Hardware AES (`crypto-aes`):** `/proc/crypto` reports `ctr-aes-apple-sio`, `cbc-aes-apple-sio`, and `ecb-aes-apple-sio` (`apple_aes`, priority 150) all `selftest: passed`.
- **NFC (`nfc`):** `apple-stockholm 0-09: NCI 1.0 controller, manufacturer 0x04, firmware 41010160, 0 RF interfaces; parked off`.
- **NVMe (`nvme`):** `APPLE SSD AP0512Z` (465.9 GiB), `32.85 °C`, TRIM advertised (`DISC-GRAN=4K`, `DISC-MAX=2T`), 256 MiB `O_DIRECT` read `10.3 GB/s` (26.2 ms); survives `s2idle`, deep sleep, and hibernation.
- **NVRAM (`nvram`):** `/dev/mtd/by-name/nvram` (`/dev/mtd3`, 1 MiB) readable via `aurora-nvram read` (36 variables parsed; read-only verification).
- **SEP (`sep`):** `apple_sep 30a600000.sep` ready in 829 ms with 12 endpoints (`cntl sbio scrd sse hdcp xars sks xarm hibe pnon skdl stac`), key store open, xART 12 live records (0 malformed), `/dev/sep-bio`, `/dev/sep-key`, `/dev/sep-attest`, `/dev/sep-pnon` present, `/dev/hwrng` read 64 bytes cleanly; survives deep sleep and hibernation.
- **CPU identification (`cpu-info`):** `lscpu` + `apple-cpufreq` (`schedutil`), 10/10 online: 4 P-cores (`policy0`, CPUs 0,7,8,9, `300–4464 MHz`) and 6 E-cores (`policy1`, CPUs 1–6, `300–2964 MHz`).
- **Keyboard backlight (`kbd-backlight`):** `/sys/class/leds/kbd_backlight/brightness` write `0 -> 64 -> 0` verified (max 255).
- **Internal microphones (`mics`):** `AppleJ815Mic` (`HQAI`, card 0) 48 kHz 3-channel capture via PipeWire (`pw-record`): `94208` frames, RMS `8.5`, `166484/282624` non-zero samples.
- **Display notch (`notch`):** `apple-dcp 286e00000.dcp: Detected display with notch of 64 pixel (shown)` (`2880x1864`).
- **USB & USB-PD (`usb`, `usb-pd`):** 3 Type-C ports (`port0` sink PD 2.0 + `port0-partner`, `port1`, `port2`), `tps6598x` PD controllers (`3-08`, `3-0a`, `3-0c`, `tps6598x_source_psy_3_08` live at 20.0 V / 1.74 A), 2 Thunderbolt/USB4 domains (`409ac0000.acio`, `401ac0000.acio`).
- **Sleep (`s2idle` + deep sleep):** 10.6 s RTC-alarm `s2idle` (`success=1 fail=0`, `speakerguardd-v2` active, 0 failed units) followed by 14.8 s RTC-alarm deep sleep (`success=2 fail=0`, `wake source: NUB.SPMI0.SW3`, `drm_aurora Stage A S2R warm restart gen=1 complete`, `speakerguardd-v2` active, Borealis `vkmark 9958`, 0 oops, 0 failed units).
- **Reboot & watchdog (`reboot`):** clean reboots across test boots (`aurora-reboot` into `90c4a208ce5f`), `apple_wdt` `/dev/watchdog0` live.

## 3. In-place GPU cold hibernation restore with live desktop (`0ae556ef1274`, boot `cd831a0f`)

Unattended `baseline -> hib -> sleep -> hib` on PR [#4187](https://github.com/aurora-silicon/linux/pull/4187) head `0ae556ef1274` with live KDE Plasma / `kwin_wayland` kept running (`KEEP_GUI=1`) and audio ON (`speakerguardd-v2` active):

| Step | Kind | Boot ID preserved | `kwin_wayland` PID | Render node | SKSM restart | GPU (vkmark) | Oops / failed | Verdict |
| --- | --- | --- | ---: | --- | --- | ---: | --- | --- |
| 0 | baseline | same (`cd831a0f`) | 16449 | `/dev/dri/renderD128` | — | 20419 | 0 / 0 | PASS |
| 1 | hibernate (22 s) | same (`cd831a0f`) | 16449 | `/dev/dri/renderD128` | 5128 us (epoch 1, 6 ASIDs) | 19003 | 0 / 0 | PASS |
| 2 | deep sleep (18.8 s) | same (`cd831a0f`) | 16449 | `/dev/dri/renderD128` | Stage A S2R (`gen=1`) | 19293 | 0 / 0 | PASS |
| 3 | hibernate (25 s) | same (`cd831a0f`) | 16449 | `/dev/dri/renderD128` | 5187 us (epoch 2, 6 ASIDs) | 13585 | 0 / 0 | PASS |

All 13 checked subsystems (GPU, DCP, ANE, HID/MTP `6/6 irq+6`, Wi-Fi `0s`, BT, SEP, AOP, USB/SMC, audio `dp=2`, Touch ID, external display) passed after every wake with 0 `fail-stop`, 0 `device wedged`, 0 duplicate `drm-aurora` debugfs warnings, 0 GPU faults, 0 DART TLB timeouts, and 0 kwin framebuffer failures.

# Feature audit 2026-12-04: Apple tech specs, Asahi and other trackers vs features.yml

Ryan asked for every Mac on the board to be checked against Apple's spec sheet, Asahi Linux and other trackers, so that
no hardware feature is missing from the tracker. This is the evidence for that change.

## Method

- For all 65 boards in `boards.yml`, the official Apple tech-spec page (support.apple.com/en-us/<id>) was read and every
  hardware capability recorded per model: display, external displays, ports, camera, mics, speakers, input, sensors,
  wireless, media engine, GPU, Neural Engine, security, power. The raw per-model data, with the URL of every page, is
  [evidence/feature-audit/20261204-apple-specs.json](../evidence/feature-audit/20261204-apple-specs.json).
- Apple support pages for features that span models: 8K / 240 Hz / VRR over HDMI (https://support.apple.com/en-us/102236),
  high-impedance headphones (https://support.apple.com/en-us/108351), Apple Platform Security (Secure Enclave, hardware
  microphone disconnect, Memory Integrity Enforcement: https://support.apple.com/guide/security/).
- Other trackers: Asahi Linux feature support (https://asahilinux.org/docs/platform/feature-support/overview/, per-SoC
  pages m1..m6), Asahi hardware docs (https://github.com/AsahiLinux/docs/tree/main/docs/hw), Fedora Asahi Remix device
  support (https://asahilinux.org/fedora/#device-support), Linux Hardware Database (probe database only, no feature rows),
  and the device list in our own `arch/arm64/boot/dts/apple` tree.
- Each candidate was then diffed against `features.yml`. New features get a `boards:` scope taken from the spec pages,
  so they appear only on Macs that have the hardware. Every new cell starts untested; no state was changed.

## New features

| id | Feature | Macs (`boards:` scope) | Count | Evidence |
|---|---|---|---|---|
| `notch` | Notch / Dynamic Island: desktop kept below the camera housing, full panel usable | Airs M2 and later, 14/16" MacBook Pros 2021 and later, OLED K models | 38/65 | Apple spec resolution with a camera-housing band (e.g. 2560x1664 Air M2+, 3024x1964 14" MBP); "Dynamic Island" on the PROLED pages; our DTs carry the notch rows (t8122-j613/j615, t8132-j713/j715, t6050-k114*). |
| `ext-display-max` | External displays at Apple's maximum count for the chip (2 / 3 / 4 / 5 / 8 at once) | every Mac; the count differs per chip and is the thing to test | 65/65 | Apple spec "Display Support": 1 (M1/M2/M3 base laptops, lid-closed 2 on Air M3+), 2-3 (Pro), 4-5 (Max), 8 (Ultra) |
| `hdmi-out` | HDMI port: native output (mode set, hot-plug) | 14/16" MBP, every Mac mini, Mac Studio, Mac Pro | 46/65 | Apple spec port list "HDMI port"; Asahi tracks "HDMI Out" per device |
| `hdmi-hfr` | HDMI 8K 60 Hz / 4K 240 Hz / VRR (48 Gbps HDMI 2.1) | HDMI Macs except M1 Pro/Max MBP, M1 mini/Studio, M2 mini (4K60) and 14" M3 MBP (4K120) | 37/65 | Apple 102236 (8K / 240 Hz / VRR: M2 Pro/Max+ MBP, mini M2 Pro, Studio 2023+, Mac Pro) + per-model spec pages for later models ("8K at 60Hz or 4K at 240Hz" over HDMI: M3 Pro/Max, M4 family, M5, M6 MBP, mini M4/M5 Pro/M6, Studio) |
| `display-audio` | Audio over HDMI / DisplayPort (incl. multichannel) | every Mac (DP alt / TB DP audio; HDMI where present) | 65/65 | Apple spec "HDMI port supports multichannel audio output"; Asahi "HDMI Audio" row; our *-dpaudio DTs |
| `gpu-rt-mesh` | GPU hardware ray tracing + mesh shading (Vulkan ray query / mesh shader) | M3 and later, MacBook Neo | 42/65 | Apple spec "Hardware-accelerated ray tracing" (M3 and later, A18 Pro); M3 family adds mesh shading |
| `gpu-neural` | GPU Neural Accelerators (per-core matrix units, compute) | M5 and later | 17/65 | Apple spec "Neural Accelerators" in the GPU (M5, M5 Pro/Max/Ultra, M6) |
| `headphones-hiz` | High-impedance headphones (auto 1.25 / 3 V RMS output) | per Apple's list; MacBook Neo not listed | 59/65 | Apple 108351 (iMac 2023+, Air 2022+, MBP 2021+, mini 2023+, Studio 2022+, Mac Pro 2023) + spec pages "advanced support for high-impedance headphones" |
| `mic-lid-disconnect` | Mic hardware disconnect on lid close (capture recovers on open) | every MacBook | 42/65 | Apple Platform Security, hardware microphone disconnect (all Apple silicon laptops) |
| `center-stage` | 12MP Center Stage camera: full-resolution modes, auto-framing crop, Desk View | M4 and later laptops and iMacs (not MacBook Neo: 1080p) | 22/65 | Apple spec "12MP Center Stage camera" + "Desk View" |
| `wifi-6ghz` | Wi-Fi 6 GHz band (Wi-Fi 6E / 7) | everything except M1 Macs, Air M2 13/15" and 13" MBP M2 (Wi-Fi 6) | 51/65 | Apple spec "Wi-Fi 6E" / "Wi-Fi 7" |
| `wifi7` | Wi-Fi 7 (320 MHz, MLO) on Apple N1 | 2026 M5 Pro/Max/Ultra, Air M5, M6 Macs | 16/65 | Apple spec "Wi-Fi 7 (802.11be)" + "Apple N1" |
| `thread` | Thread radio (802.15.4) on Apple N1 | same N1 Macs | 16/65 | Apple spec "Thread" networking (Apple N1) |
| `touchbar` | Touch Bar (display + touch) | 13" MacBook Pro M1 (J293) and M2 (J493) | 2/65 | Apple spec "Touch Bar"; Asahi "Touch Bar" row (6.15) |
| `sep` | Secure Enclave: mailbox, secure storage, TRNG | every Mac | 65/65 | Apple Platform Security, Secure Enclave; Asahi tracks SEP separately from Touch ID |
| `magsafe` | MagSafe 3 charging + charge LED (amber/green) | Air M2 and later, 14/16" MBP | 38/65 | Apple spec "MagSafe 3 port"; Fedora Asahi "MagSafe" row |
| `usb-pd` | USB-C power delivery: charge from any USB-C port, fast charge, power to devices | every Mac | 65/65 | Apple spec "Charging" / fast-charge lines + USB-C power adapter; Asahi "USB-PD" row |
| `cpuidle` | CPU idle states (deep idle, residency) | every Mac | 65/65 | Asahi "cpuidle" row; our *-cpuidle / psci-idle DTs |
| `perf-pmu` | CPU performance counters (perf on every core type) | every Mac | 65/65 | Asahi "PMU" row; DT apple,*-pmu |
| `sme` | Arm SME matrix unit (M4 and later) | M4 and later (MacBook Neo A18 Pro: to verify) | 29/65 | Asahi hw/soc/accelerators (AMX on M1-M3, Arm SME on M4+) |
| `mte` | Memory tagging (EMTE / Memory Integrity Enforcement, M5 and later) | M5 and later | 17/65 | Apple Platform Security, Memory Integrity Enforcement (EMTE) "A19 and M5 or later" |
| `reboot` | Reboot, power off, watchdog | every Mac | 65/65 | Asahi "Watchdog" row; DT apple,*-wdt, smc-reboot |
| `nvram` | Boot NVRAM: set startup disk, reboot to macOS / recovery | every Mac | 65/65 | Asahi "SPI NOR" row (asahi-nvram: startup disk) |
| `nvme` | Internal NVMe storage (ANS): throughput, TRIM, flush across sleep | every Mac | 65/65 | Asahi "NVMe" row; Apple spec "SSD" |
| `av1` | AV1 hardware decode (M3 / A18 Pro and later) | M3 and later, MacBook Neo | 42/65 | Apple spec media engine "AV1 decode" (M3 and later, A18 Pro) |
| `usb4-pcie` | Thunderbolt / USB4 PCIe tunnelling (docks, NVMe enclosures) | every Mac with Thunderbolt (not MacBook Neo) | 64/65 | Asahi splits Thunderbolt into base / PCIe / DP adaptors; Apple spec "Thunderbolt" ports |
| `tb5` | Thunderbolt 5 (80 Gb/s, 120 Gb/s Bandwidth Boost) | M4 Pro/Max, M3 Ultra Studio, M5 Pro/Max/Ultra | 18/65 | Apple spec "Thunderbolt 5 (up to 120Gb/s)" |
| `usb-a` | USB-A ports | Mac mini M1/M2/M2 Pro, every Mac Studio, Mac Pro | 12/65 | Apple spec "USB-A ports"; Asahi/Fedora "USB-A" row |
| `wake-on-lan` | Wake on LAN (wake from sleep by magic packet) | Macs with built-in Ethernet | 23/65 | Apple sleep/wake "Wake for network access" |
| `pcie-slots` | Mac Pro PCIe Gen 4 slots (third-party cards) | Mac Pro | 1/65 | Apple spec Mac Pro 2023 (111343 / rack 111836): six PCIe Gen 4 slots; Asahi "PCIe (GE)" |
| `sata` | Mac Pro internal SATA ports | Mac Pro | 1/65 | Apple spec Mac Pro 2023: two internal SATA ports; Fedora Asahi "AHCI/SATA" |

## Existing features now scoped (instead of manual ➖ cells)

The not-applicable cells these scopes replace were removed from `status/` (all were `na`, each note agreed with the spec
page); the board still shows ➖ on those Macs because `hv render` marks out-of-scope cells as not applicable.

| id | Scope | Count |
|---|---|---|
| `display` | Internal panel only: laptops + iMacs (Mac mini/Studio/Pro have none) | 49/65 |
| `sensors-aop` | ALS/True Tone/lid angle: laptops + iMacs | 49/65 |
| `refresh` | ProMotion: 14/16" MacBook Pros (adds J804 M6, missing from the 1d00141 list) | 30/65 |
| `vrr` | ProMotion adaptive sync on the internal panel (external HDMI VRR is now hdmi-hfr) | 30/65 |
| `hdr` | Liquid Retina XDR / PROLED XDR panels | 30/65 |
| `sdcard` | "SDXC card slot": 14/16" MBP + every Mac Studio | 38/65 |
| `ethernet` | Desktops + every iMac (4-port standard, 2-port configure-to-order) | 23/65 |
| `hdmi-cec` | Macs with an HDMI port | 46/65 |
| `battery` | Laptops | 42/65 |
| `camera` | Laptops + iMacs | 49/65 |
| `cam-privacy-led` | Laptops + iMacs | 49/65 |
| `mics` | Laptops + iMacs (no built-in mics on mini/Studio/Pro pages) | 49/65 |
| `kbd-backlight` | Laptops except MacBook Neo (no backlit keyboard on its spec page; reviews confirm) | 41/65 |
| `prores` | Not on base M1 (no ProRes engine; Asahi lists it as n/a); every later chip incl. A18 Pro lists ProRes | 60/65 |

Renamed for accuracy (same id, same cells): `vrr` (internal ProMotion panel), `hdr` (mini-LED / tandem OLED),
`touchid` (built-in or Magic Keyboard with Touch ID; the Secure Enclave is now `sep`), `video` (AV1 moved to `av1`),
`sdcard` (the Mac Studio reader is not the GL9755), `ethernet` (adds 2.5 GbE on the M5 Pro / M6 Mac mini and M6 iMac).

## Wrong or doubtful facts found (flagged, not changed here)

| Where | What | Evidence | Suggested fix |
|---|---|---|---|
| `status/j413, j473, j613, j615, j616s, j700` `nfc: na` ("no NFC") | Our own DTs (from the ADT) carry a Stockholm NFC node on t8112-j413, t8112-j473, t8122 (J613/J615), t6040-j616s and t8140-j700, also on t8103, t600x, t602x, J415/J493, J616c, J773s, J575c. Apple's spec pages never list NFC (internal part). | linux `arch/arm64/boot/dts/apple/{t8122-peripheral-buses.dtsi, t6040-j616s.dts, t8140-j700.dts}` | Re-check against the live ADT and set those cells back to untested where the node exists |
| `status/j473` `touchid: na` ("no Touch ID sensor") | The Mac mini supports the Magic Keyboard with Touch ID (Apple spec "Touch ID" via keyboard); the row now names that path | https://support.apple.com/en-us/111837 | Test with a Magic Keyboard with Touch ID or keep na with that reason |
| `status/j473` `input: na` | Same: desktops use Magic Keyboard / Trackpad over USB / Bluetooth | https://support.apple.com/en-us/111837 | Decide: scope `input` to laptops, or test external Magic accessories |
| `status/j700` `input: working` (row says Force Touch) | MacBook Neo has a Multi-Touch trackpad, Apple lists no Force Touch (reviews: mechanical click) | https://support.apple.com/en-us/126322 | Note in the cell that Force Touch is not present |
| `j700` `touchid` | Touch ID only on the 512 GB MacBook Neo; the 256 GB model has a Lock key | https://support.apple.com/en-us/126322 | Record which config was tested |
| `j700` `wifi` | The J700 DT has a MediaTek PCIe Wi-Fi part (pci14c3:7932), not Broadcom | `t8140-j700.dts` | Note the radio in the row evidence |
| `boards.yml` `j833ct` | Apple sells two iMac M6 models (two-port 148298, four-port 148299) with different ports, Ethernet, Touch ID and display count; every earlier iMac is two board ids | https://support.apple.com/en-us/148298, https://support.apple.com/en-us/148299 | Confirm on hardware which model J833ct is (or whether it covers both) |
| `boards.yml` M5 Max / M5 Ultra `soc: T6050` | Apple's M5 Max and Ultra are different chips from the M5 Pro (GPU 32/40 vs 16/20 cores, 2 vs 1 encode/ProRes engines; Ultra = 2x Max). Our DT models them as t6050 + `t6050-max.dtsi` / `t6050-ultra.dtsi`, so the column is consistent with the tree but hides the tier | https://support.apple.com/en-us/126318, https://support.apple.com/en-us/128107 | Optional: add a `variant` (Pro/Max/Ultra) to boards.yml |
| `features.yml` `refresh/vrr/hdr` (1d00141) | The list missed J804 (MacBook Pro 14" M6: 120 Hz Liquid Retina XDR, 1600 nits HDR) | https://support.apple.com/en-us/148300 | Added here |

## Considered and not added

| Spec item | Why no row |
|---|---|
| Spatial Audio / Dolby Atmos, force-cancelling woofers, six-speaker systems | Speaker hardware is the `speakers` row; Spatial Audio/Atmos are software renderers |
| Studio-quality three-mic array, Voice Isolation / Wide Spectrum, "Hey Siri" | `mics` row (HQ + LP mic paths); the modes are macOS DSP |
| Fast charge (50 % in 30 min) | Part of `usb-pd` / `magsafe` |
| High Power Mode (16" MBP Max, 14" M3 Max and later) | `power-profiles` performance budget |
| XDR / DICOM reference modes, nano-texture, P3 / Adobe RGB | Panel presets and a glass option; colour management is under `display` / `hdr` |
| Genlock (PROLED K models, TB5) | Apple: "enabled by compatible third-party hardware and software"; no Linux interface to test |
| ProRes RAW | macOS software decode path on top of the ProRes engine; no separate block |
| Fn / Globe key, Lock key | `input` |
| Hibernate, RTC timekeeping, DRAM DVFS (PMP), power telemetry, SoC die sensors, USB gadget, DFU revive, debug UART, hardware RNG, inline NVMe crypto | Trackers list them as infrastructure; covered by `smc`, `deep-sleep`, `power-profiles`, `sep`, `nvme`, or lab tooling. Can be added if we want to score them |
| AMX (M1-M3) | Undocumented coprocessor with no Linux user interface; SME (M4+) is the user-visible successor and has a row |

## Per-model coverage

Every board was read against its Apple tech-spec page. Applicable new and re-scoped features per board:

| Board | Model (Apple) | Spec page | Scoped features that apply |
|---|---|---|---|
| `j316s` | MacBook Pro (16-inch, 2021) with M1 Pro | [111901](https://support.apple.com/en-us/111901) [108052](https://support.apple.com/en-us/108052) | magsafe, usb4-pcie, hdmi-out, headphones-hiz, notch, mic-lid-disconnect |
| `j313` | MacBook Air (M1, 2020) | [111883](https://support.apple.com/en-us/111883) [102869](https://support.apple.com/en-us/102869) | usb4-pcie, mic-lid-disconnect |
| `j293` | MacBook Pro (13-inch, M1, 2020) | [111893](https://support.apple.com/en-us/111893) [108052](https://support.apple.com/en-us/108052) | touchbar, usb4-pcie, mic-lid-disconnect |
| `j314s` | MacBook Pro (14-inch, 2021) with M1 Pro | [111902](https://support.apple.com/en-us/111902) [108052](https://support.apple.com/en-us/108052) | magsafe, usb4-pcie, hdmi-out, headphones-hiz, notch, mic-lid-disconnect |
| `j314c` | MacBook Pro (14-inch, 2021) with M1 Max | [111902](https://support.apple.com/en-us/111902) [111901](https://support.apple.com/en-us/111901) [108052](https://support.apple.com/en-us/108052) | magsafe, usb4-pcie, hdmi-out, headphones-hiz, notch, mic-lid-disconnect |
| `j316c` | MacBook Pro (16-inch, 2021) with M1 Max | [111901](https://support.apple.com/en-us/111901) [108052](https://support.apple.com/en-us/108052) | magsafe, usb4-pcie, hdmi-out, headphones-hiz, notch, mic-lid-disconnect |
| `j274` | Mac mini (M1, 2020) | [111894](https://support.apple.com/en-us/111894) [102852](https://support.apple.com/en-us/102852) | usb-a, usb4-pcie, hdmi-out, wake-on-lan |
| `j375c` | Mac Studio (2022) with M1 Max | [111900](https://support.apple.com/en-us/111900) [102231](https://support.apple.com/en-us/102231) | usb-a, usb4-pcie, hdmi-out, headphones-hiz, wake-on-lan |
| `j375d` | Mac Studio (2022) with M1 Ultra | [111900](https://support.apple.com/en-us/111900) [102231](https://support.apple.com/en-us/102231) | usb-a, usb4-pcie, hdmi-out, headphones-hiz, wake-on-lan |
| `j456` | iMac (24-inch, M1, 2021), four ports (two Thunderbolt/USB 4 + two USB 3) | [111895](https://support.apple.com/en-us/111895) [108054](https://support.apple.com/en-us/108054) | usb4-pcie, wake-on-lan |
| `j457` | iMac (24-inch, M1, 2021), two ports (two Thunderbolt/USB 4) | [111895](https://support.apple.com/en-us/111895) [108054](https://support.apple.com/en-us/108054) | usb4-pcie, wake-on-lan |
| `j413` | MacBook Air (M2, 2022) 13-inch | [111867](https://support.apple.com/en-us/111867) | magsafe, usb4-pcie, headphones-hiz, notch, mic-lid-disconnect |
| `j473` | Mac mini (2023), M2 | [111837](https://support.apple.com/en-us/111837) | usb-a, usb4-pcie, hdmi-out, headphones-hiz, wifi-6ghz, wake-on-lan |
| `j415` | MacBook Air (15-inch, M2, 2023) | [111346](https://support.apple.com/en-us/111346) | magsafe, usb4-pcie, headphones-hiz, notch, mic-lid-disconnect |
| `j493` | MacBook Pro (13-inch, M2, 2022) | [111869](https://support.apple.com/en-us/111869) | touchbar, usb4-pcie, headphones-hiz, mic-lid-disconnect |
| `j414s` | MacBook Pro (14-inch, 2023), M2 Pro | [111340](https://support.apple.com/en-us/111340) | magsafe, usb4-pcie, hdmi-out, hdmi-hfr, headphones-hiz, notch, wifi-6ghz, mic-lid-disconnect |
| `j414c` | MacBook Pro (14-inch, 2023), M2 Max | [111340](https://support.apple.com/en-us/111340) | magsafe, usb4-pcie, hdmi-out, hdmi-hfr, headphones-hiz, notch, wifi-6ghz, mic-lid-disconnect |
| `j416s` | MacBook Pro (16-inch, 2023), M2 Pro | [111838](https://support.apple.com/en-us/111838) | magsafe, usb4-pcie, hdmi-out, hdmi-hfr, headphones-hiz, notch, wifi-6ghz, mic-lid-disconnect |
| `j416c` | MacBook Pro (16-inch, 2023), M2 Max | [111838](https://support.apple.com/en-us/111838) | magsafe, usb4-pcie, hdmi-out, hdmi-hfr, headphones-hiz, notch, wifi-6ghz, mic-lid-disconnect |
| `j474s` | Mac mini (2023), M2 Pro | [111837](https://support.apple.com/en-us/111837) | usb-a, usb4-pcie, hdmi-out, hdmi-hfr, headphones-hiz, wifi-6ghz, wake-on-lan |
| `j475c` | Mac Studio (2023), M2 Max | [111835](https://support.apple.com/en-us/111835) | usb-a, usb4-pcie, hdmi-out, hdmi-hfr, headphones-hiz, wifi-6ghz, wake-on-lan |
| `j475d` | Mac Studio (2023), M2 Ultra | [111835](https://support.apple.com/en-us/111835) | usb-a, usb4-pcie, hdmi-out, hdmi-hfr, headphones-hiz, wifi-6ghz, wake-on-lan |
| `j180d` | Mac Pro (2023), M2 Ultra (tower and rack) | [111343](https://support.apple.com/en-us/111343) [111836](https://support.apple.com/en-us/111836) | usb-a, usb4-pcie, hdmi-out, hdmi-hfr, headphones-hiz, wifi-6ghz, wake-on-lan, pcie-slots, sata |
| `j613` | MacBook Air (13-inch, M3, 2024) | [118551](https://support.apple.com/en-us/118551) | magsafe, usb4-pcie, headphones-hiz, notch, wifi-6ghz, av1, gpu-rt-mesh, mic-lid-disconnect |
| `j615` | MacBook Air (15-inch, M3, 2024) | [118552](https://support.apple.com/en-us/118552) | magsafe, usb4-pcie, headphones-hiz, notch, wifi-6ghz, av1, gpu-rt-mesh, mic-lid-disconnect |
| `j504` | MacBook Pro (14-inch, M3, Nov 2023) | [117735](https://support.apple.com/en-us/117735) | magsafe, usb4-pcie, hdmi-out, headphones-hiz, notch, wifi-6ghz, av1, gpu-rt-mesh, mic-lid-disconnect |
| `j433` | iMac (24-inch, 2023, Two ports) | [117733](https://support.apple.com/en-us/117733) | usb4-pcie, headphones-hiz, wifi-6ghz, av1, gpu-rt-mesh, wake-on-lan |
| `j434` | iMac (24-inch, 2023, Four ports) | [117734](https://support.apple.com/en-us/117734) | usb4-pcie, headphones-hiz, wifi-6ghz, av1, gpu-rt-mesh, wake-on-lan |
| `j514s` | MacBook Pro (14-inch, M3 Pro, Nov 2023) | [117736](https://support.apple.com/en-us/117736) | magsafe, usb4-pcie, hdmi-out, hdmi-hfr, headphones-hiz, notch, wifi-6ghz, av1, gpu-rt-mesh, mic-lid-disconnect |
| `j516s` | MacBook Pro (16-inch, M3 Pro, Nov 2023) | [117737](https://support.apple.com/en-us/117737) | magsafe, usb4-pcie, hdmi-out, hdmi-hfr, headphones-hiz, notch, wifi-6ghz, av1, gpu-rt-mesh, mic-lid-disconnect |
| `j514c` | MacBook Pro (14-inch, M3 Max 16-core CPU / 40-core GPU, Nov 2023) | [117736](https://support.apple.com/en-us/117736) | magsafe, usb4-pcie, hdmi-out, hdmi-hfr, headphones-hiz, notch, wifi-6ghz, av1, gpu-rt-mesh, mic-lid-disconnect |
| `j516c` | MacBook Pro (16-inch, M3 Max 16-core CPU / 40-core GPU, Nov 2023) | [117737](https://support.apple.com/en-us/117737) | magsafe, usb4-pcie, hdmi-out, hdmi-hfr, headphones-hiz, notch, wifi-6ghz, av1, gpu-rt-mesh, mic-lid-disconnect |
| `j514m` | MacBook Pro (14-inch, M3 Max 14-core CPU / 30-core GPU, Nov 2023) | [117736](https://support.apple.com/en-us/117736) | magsafe, usb4-pcie, hdmi-out, hdmi-hfr, headphones-hiz, notch, wifi-6ghz, av1, gpu-rt-mesh, mic-lid-disconnect |
| `j516m` | MacBook Pro (16-inch, M3 Max 14-core CPU / 30-core GPU, Nov 2023) | [117737](https://support.apple.com/en-us/117737) | magsafe, usb4-pcie, hdmi-out, hdmi-hfr, headphones-hiz, notch, wifi-6ghz, av1, gpu-rt-mesh, mic-lid-disconnect |
| `j575d` | Mac Studio (2025) with M3 Ultra | [122211](https://support.apple.com/en-us/122211) | usb-a, usb4-pcie, tb5, hdmi-out, hdmi-hfr, headphones-hiz, wifi-6ghz, av1, gpu-rt-mesh, wake-on-lan |
| `j616s` | MacBook Pro (16-inch, M4 Pro, 2024) | [121554](https://support.apple.com/en-us/121554) [108052](https://support.apple.com/en-us/108052) | magsafe, usb4-pcie, tb5, hdmi-out, hdmi-hfr, headphones-hiz, center-stage, notch, wifi-6ghz, av1, gpu-rt-mesh, mic-lid-disconnect, sme |
| `j713` | MacBook Air (13-inch, M4, 2025) | [122209](https://support.apple.com/en-us/122209) [102869](https://support.apple.com/en-us/102869) | magsafe, usb4-pcie, headphones-hiz, center-stage, notch, wifi-6ghz, av1, gpu-rt-mesh, mic-lid-disconnect, sme |
| `j604` | MacBook Pro (14-inch, M4, 2024) | [121552](https://support.apple.com/en-us/121552) [108052](https://support.apple.com/en-us/108052) | magsafe, usb4-pcie, hdmi-out, hdmi-hfr, headphones-hiz, center-stage, notch, wifi-6ghz, av1, gpu-rt-mesh, mic-lid-disconnect, sme |
| `j715` | MacBook Air (15-inch, M4, 2025) | [122210](https://support.apple.com/en-us/122210) [102869](https://support.apple.com/en-us/102869) | magsafe, usb4-pcie, headphones-hiz, center-stage, notch, wifi-6ghz, av1, gpu-rt-mesh, mic-lid-disconnect, sme |
| `j773g` | Mac mini (M4, 2024) | [121555](https://support.apple.com/en-us/121555) [102852](https://support.apple.com/en-us/102852) | usb4-pcie, hdmi-out, hdmi-hfr, headphones-hiz, wifi-6ghz, av1, gpu-rt-mesh, wake-on-lan, sme |
| `j623` | iMac (24-inch, 2024, Two ports) | [121556](https://support.apple.com/en-us/121556) [108054](https://support.apple.com/en-us/108054) | usb4-pcie, headphones-hiz, center-stage, wifi-6ghz, av1, gpu-rt-mesh, wake-on-lan, sme |
| `j624` | iMac (24-inch, 2024, Four ports) | [121557](https://support.apple.com/en-us/121557) [108054](https://support.apple.com/en-us/108054) | usb4-pcie, headphones-hiz, center-stage, wifi-6ghz, av1, gpu-rt-mesh, wake-on-lan, sme |
| `j614s` | MacBook Pro (14-inch, M4 Pro, 2024) | [121553](https://support.apple.com/en-us/121553) [108052](https://support.apple.com/en-us/108052) | magsafe, usb4-pcie, tb5, hdmi-out, hdmi-hfr, headphones-hiz, center-stage, notch, wifi-6ghz, av1, gpu-rt-mesh, mic-lid-disconnect, sme |
| `j773s` | Mac mini (M4 Pro, 2024) | [121555](https://support.apple.com/en-us/121555) [102852](https://support.apple.com/en-us/102852) | usb4-pcie, tb5, hdmi-out, hdmi-hfr, headphones-hiz, wifi-6ghz, av1, gpu-rt-mesh, wake-on-lan, sme |
| `j614c` | MacBook Pro (14-inch, M4 Max, 2024) | [121553](https://support.apple.com/en-us/121553) [108052](https://support.apple.com/en-us/108052) | magsafe, usb4-pcie, tb5, hdmi-out, hdmi-hfr, headphones-hiz, center-stage, notch, wifi-6ghz, av1, gpu-rt-mesh, mic-lid-disconnect, sme |
| `j616c` | MacBook Pro (16-inch, M4 Max, 2024) | [121554](https://support.apple.com/en-us/121554) [108052](https://support.apple.com/en-us/108052) | magsafe, usb4-pcie, tb5, hdmi-out, hdmi-hfr, headphones-hiz, center-stage, notch, wifi-6ghz, av1, gpu-rt-mesh, mic-lid-disconnect, sme |
| `j575c` | Mac Studio (2025), M4 Max | [122211](https://support.apple.com/en-us/122211) [102231](https://support.apple.com/en-us/102231) | usb-a, usb4-pcie, tb5, hdmi-out, hdmi-hfr, headphones-hiz, wifi-6ghz, av1, gpu-rt-mesh, wake-on-lan, sme |
| `k114s` | MacBook Pro (14-inch PROLED XDR, M5 Pro or M5 Max) - M5 Pro config | [148301](https://support.apple.com/en-us/148301) [301343](https://support.apple.com/en-us/docs/mac/301343) [108052](https://support.apple.com/en-us/108052) [149399](https://support.apple.com/en-us/149399) | magsafe, usb4-pcie, tb5, hdmi-out, hdmi-hfr, headphones-hiz, center-stage, notch, wifi-6ghz, wifi7, thread, av1, gpu-rt-mesh, gpu-neural, mic-lid-disconnect, sme, mte |
| `j813` | MacBook Air (13-inch, M5) | [126320](https://support.apple.com/en-us/126320) [301288](https://support.apple.com/en-us/docs/mac/301288) [102869](https://support.apple.com/en-us/102869) [125721](https://support.apple.com/en-us/125721) | magsafe, usb4-pcie, headphones-hiz, center-stage, notch, wifi-6ghz, wifi7, thread, av1, gpu-rt-mesh, gpu-neural, mic-lid-disconnect, sme, mte |
| `j815` | MacBook Air (15-inch, M5) | [126321](https://support.apple.com/en-us/126321) [301287](https://support.apple.com/en-us/docs/mac/301287) [102869](https://support.apple.com/en-us/102869) [125764](https://support.apple.com/en-us/125764) | magsafe, usb4-pcie, headphones-hiz, center-stage, notch, wifi-6ghz, wifi7, thread, av1, gpu-rt-mesh, gpu-neural, mic-lid-disconnect, sme, mte |
| `j704` | MacBook Pro (14-inch, M5) | [125405](https://support.apple.com/en-us/125405) [301274](https://support.apple.com/en-us/docs/mac/301274) [108052](https://support.apple.com/en-us/108052) [123173](https://support.apple.com/en-us/123173) | magsafe, usb4-pcie, hdmi-out, hdmi-hfr, headphones-hiz, center-stage, notch, wifi-6ghz, av1, gpu-rt-mesh, gpu-neural, mic-lid-disconnect, sme, mte |
| `j714s` | MacBook Pro (14-inch, M5 Pro or M5 Max) - M5 Pro config | [126318](https://support.apple.com/en-us/126318) [301289](https://support.apple.com/en-us/docs/mac/301289) [108052](https://support.apple.com/en-us/108052) [125819](https://support.apple.com/en-us/125819) | magsafe, usb4-pcie, tb5, hdmi-out, hdmi-hfr, headphones-hiz, center-stage, notch, wifi-6ghz, wifi7, thread, av1, gpu-rt-mesh, gpu-neural, mic-lid-disconnect, sme, mte |
| `j714c` | MacBook Pro (14-inch, M5 Pro or M5 Max) - M5 Max config | [126318](https://support.apple.com/en-us/126318) [301289](https://support.apple.com/en-us/docs/mac/301289) [108052](https://support.apple.com/en-us/108052) [125819](https://support.apple.com/en-us/125819) | magsafe, usb4-pcie, tb5, hdmi-out, hdmi-hfr, headphones-hiz, center-stage, notch, wifi-6ghz, wifi7, thread, av1, gpu-rt-mesh, gpu-neural, mic-lid-disconnect, sme, mte |
| `j716s` | MacBook Pro (16-inch, M5 Pro or M5 Max) - M5 Pro config | [126319](https://support.apple.com/en-us/126319) [301286](https://support.apple.com/en-us/docs/mac/301286) [108052](https://support.apple.com/en-us/108052) [125836](https://support.apple.com/en-us/125836) | magsafe, usb4-pcie, tb5, hdmi-out, hdmi-hfr, headphones-hiz, center-stage, notch, wifi-6ghz, wifi7, thread, av1, gpu-rt-mesh, gpu-neural, mic-lid-disconnect, sme, mte |
| `j716c` | MacBook Pro (16-inch, M5 Pro or M5 Max) - M5 Max config | [126319](https://support.apple.com/en-us/126319) [301286](https://support.apple.com/en-us/docs/mac/301286) [108052](https://support.apple.com/en-us/108052) [125836](https://support.apple.com/en-us/125836) | magsafe, usb4-pcie, tb5, hdmi-out, hdmi-hfr, headphones-hiz, center-stage, notch, wifi-6ghz, wifi7, thread, av1, gpu-rt-mesh, gpu-neural, mic-lid-disconnect, sme, mte |
| `j873s` | Mac mini (M6 or M5 Pro) - M5 Pro config | [128108](https://support.apple.com/en-us/128108) [301315](https://support.apple.com/en-us/docs/mac/301315) [102852](https://support.apple.com/en-us/102852) [148521](https://support.apple.com/en-us/148521) | usb4-pcie, tb5, hdmi-out, hdmi-hfr, headphones-hiz, wifi-6ghz, wifi7, thread, av1, gpu-rt-mesh, gpu-neural, wake-on-lan, sme, mte |
| `j775c` | Mac Studio (M5 Max or M5 Ultra) - M5 Max config | [128107](https://support.apple.com/en-us/128107) [301314](https://support.apple.com/en-us/docs/mac/301314) [102231](https://support.apple.com/en-us/102231) [127339](https://support.apple.com/en-us/127339) | usb-a, usb4-pcie, tb5, hdmi-out, hdmi-hfr, headphones-hiz, wifi-6ghz, wifi7, thread, av1, gpu-rt-mesh, gpu-neural, wake-on-lan, sme, mte |
| `j775d` | Mac Studio (M5 Max or M5 Ultra) - M5 Ultra config | [128107](https://support.apple.com/en-us/128107) [301314](https://support.apple.com/en-us/docs/mac/301314) [102231](https://support.apple.com/en-us/102231) [127339](https://support.apple.com/en-us/127339) | usb-a, usb4-pcie, tb5, hdmi-out, hdmi-hfr, headphones-hiz, wifi-6ghz, wifi7, thread, av1, gpu-rt-mesh, gpu-neural, wake-on-lan, sme, mte |
| `k114c` | MacBook Pro (14-inch PROLED XDR, M5 Pro or M5 Max) - M5 Max config | [148301](https://support.apple.com/en-us/148301) [301343](https://support.apple.com/en-us/docs/mac/301343) [108052](https://support.apple.com/en-us/108052) [149399](https://support.apple.com/en-us/149399) | magsafe, usb4-pcie, tb5, hdmi-out, hdmi-hfr, headphones-hiz, center-stage, notch, wifi-6ghz, wifi7, thread, av1, gpu-rt-mesh, gpu-neural, mic-lid-disconnect, sme, mte |
| `k116s` | MacBook Pro (16-inch PROLED XDR, M5 Pro or M5 Max) - M5 Pro config | [148302](https://support.apple.com/en-us/148302) [301344](https://support.apple.com/en-us/docs/mac/301344) [108052](https://support.apple.com/en-us/108052) [149400](https://support.apple.com/en-us/149400) | magsafe, usb4-pcie, tb5, hdmi-out, hdmi-hfr, headphones-hiz, center-stage, notch, wifi-6ghz, wifi7, thread, av1, gpu-rt-mesh, gpu-neural, mic-lid-disconnect, sme, mte |
| `k116c` | MacBook Pro (16-inch PROLED XDR, M5 Pro or M5 Max) - M5 Max config | [148302](https://support.apple.com/en-us/148302) [301344](https://support.apple.com/en-us/docs/mac/301344) [108052](https://support.apple.com/en-us/108052) [149400](https://support.apple.com/en-us/149400) | magsafe, usb4-pcie, tb5, hdmi-out, hdmi-hfr, headphones-hiz, center-stage, notch, wifi-6ghz, wifi7, thread, av1, gpu-rt-mesh, gpu-neural, mic-lid-disconnect, sme, mte |
| `j804` | MacBook Pro (14-inch, M6) [2026] | [148300](https://support.apple.com/en-us/148300) | magsafe, usb4-pcie, hdmi-out, hdmi-hfr, headphones-hiz, center-stage, notch, wifi-6ghz, wifi7, thread, av1, gpu-rt-mesh, gpu-neural, mic-lid-disconnect, sme, mte |
| `j873g` | Mac mini (M6) [2026] (Apple page title: 'Mac mini (M6 or M5 Pro)') | [128108](https://support.apple.com/en-us/128108) | usb4-pcie, hdmi-out, hdmi-hfr, headphones-hiz, wifi-6ghz, wifi7, thread, av1, gpu-rt-mesh, gpu-neural, wake-on-lan, sme, mte |
| `j833ct` | iMac (24-inch, M6) [2026]; Apple sells 'Two ports' (10-core CPU/10-core GPU) and 'Four ports' (12-core CPU/12-core GPU) | [148299](https://support.apple.com/en-us/148299) [148298](https://support.apple.com/en-us/148298) | usb4-pcie, headphones-hiz, center-stage, wifi-6ghz, wifi7, thread, av1, gpu-rt-mesh, gpu-neural, wake-on-lan, sme, mte |
| `j700` | MacBook Neo (13-inch, A18 Pro) [2026] | [126322](https://support.apple.com/en-us/126322) | wifi-6ghz, av1, gpu-rt-mesh, mic-lid-disconnect |

Unscoped new features (every Mac): `ext-display-max`, `display-audio`, `sep`, `usb-pd`, `cpuidle`, `perf-pmu`, `reboot`, `nvram`, `nvme`.


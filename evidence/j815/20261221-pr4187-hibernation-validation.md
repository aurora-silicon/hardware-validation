# J815 · hibernation, sleep and device checks on linux #4187 at `ad0d84f4f9dd`

MacBook Air 15-inch, M5 (Mac17,4, `J815`, T8142, G17G), 2026-12-21. Owner machine.

## Stack under test

This is a development stack, not the default install. Rows set from this file say so in their note.

| Part | Version |
| --- | --- |
| Stub / system firmware | 27.2 / 27.2 |
| Aura | Stage 2 `1.0.0b23-9-g1a73c44b` (with hibernation enabled) |
| Kernel | [linux #4187](https://github.com/aurora-silicon/linux/pull/4187) head `ad0d84f4f9dd`, built as `7.3.0-aurora-j815-dev #6` |
| Mesa | Borealis, Mesa 27.0.0-devel `e5f57251ff` |
| Userland | Arch Linux ARM, KDE Plasma (Wayland) |

The kernel cmdline is not the default. Besides `root=`, `rdinit=` and the swap-file `resume=`/`resume_offset=` that hibernation
needs, it carries `user4k=on pcie_aspm=off apple_sep.xart_writes=0 apple_sep.provision_keybag=0`. The two `apple_sep`
parameters are not known to this kernel and are ignored (it logs that).

## Hibernation and sleep cycles

The unattended cycle script stops the desktop session, runs every check, then sleeps or hibernates and checks again after each
wake. Hibernation means a real image write, power-off and cold restore, and the boot ID is the same before and after.
GPU = headless `vkmark` score (clear + cube). HID = the internal keyboard and trackpad input devices are present, and 6 of 6 report requests to the
trackpad controller are answered, with its interrupts advancing. Audio = the speaker and microphone cards plus both DisplayPort audio cards, and speakerguardd v2 active.
Ext = the USB-C DisplayPort partner reconnected and its connector reported connected.

**Run A, kernel `ad0d84f4f9dd`** (`baseline → hibernate → deep sleep`, USB-C to HDMI adapter and monitor attached):

| Step | Kind | Resume | GPU | Display | ANE | HID | Wi-Fi | BT | SEP | AOP | USB | Audio | Touch ID | Ext | Oops | Failed units | Verdict |
| --- | --- | --- | ---: | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | ---: | ---: | --- |
| 0 | baseline | OK | 21276 | OK | OK | 6/6 | OK | OK | OK | OK | OK | OK | OK | OK | 0 | 0 | PASS |
| 1 | hibernate | OK | 20629 | OK | OK | 6/6 | OK | OK | OK | OK | OK | OK | OK | OK | 0 | 0 | PASS |
| 2 | deep sleep | OK | 14769 | OK | OK | 6/6 | OK | OK | OK | OK | OK | OK | OK | OK | 0 | 0 | PASS |

- The hibernation restore took about 21 s from power-on to a working system. Deep sleep lasted 18.6 s and ended on a timed wake.
- After the restore, the GPU driver stops the instance left from before hibernation and probes the GPU again. The GPU was
  usable about 3 s later.
- 0 DisplayPort or DisplayPort-audio service admission failures after the restore. On the kernel before this head these
  services failed admission after a restore, and the external display stayed dark.
- `ad0d84f4f9dd` adds only that external-display change on top of `fb2f319c2618`. The rest of the stack is identical.

**Run B, kernel `fb2f319c2618` (same Aura and Mesa)** (`baseline → sleep → hibernate → sleep → sleep → hibernate`): 6/6 PASS.

| Step | Kind | Duration | GPU | ANE | HID | Oops | Failed units |
| --- | --- | ---: | ---: | --- | --- | ---: | ---: |
| 0 | baseline | – | 21580 | OK | 6/6 | 0 | 0 |
| 1 | deep sleep | 18.4 s | 20261 | OK | 6/6 | 0 | 0 |
| 2 | hibernate | 19 s | 12178 | OK, camera ANE path live | 6/6 | 0 | 0 |
| 3 | deep sleep | 18.5 s | 15394 | OK | 6/6 | 0 | 0 |
| 4 | deep sleep | 18.5 s | 20311 | OK | 6/6 | 0 | 0 |
| 5 | hibernate | 18 s | 18200 | OK, camera ANE path live | 6/6 | 0 | 0 |

GPU scores are taken at each step's check, after the other checks. A run taken right after each restore scored 21135 and 20863.
In Run B the display, Wi-Fi, BT, SEP, AOP and USB columns were OK at every step, with 0 SELinux denials at the end.

## Device checks on the same boot, after both runs

These ran on the booted `ad0d84f4f9dd` kernel, after a hibernation and a deep sleep, with the desktop running.

- **GPU**: under load the GPU reached its top performance state, 12 (1578 MHz). Vulkan reports `Apple M5 (G17G C0)`, driver
  Borealis.
- **Neural Engine**: the camera-denoise network ran on the ANE. Its output matched the reference output (100.00% of luma within
  1). The ANE parked 3 s after the run.
- **CPU PMU**: `perf` counted cycles and instructions on both core types. The P core ran at 4.19 GHz with IPC 5.45, the E core at
  2.70 GHz with IPC 4.12. All 10 CPUs were online, and 9 went offline and came back.
- **JPEG**: encode on both engines, 720p and 1080p: 4/4, worst luma PSNR 42.6 dB. Decode on both engines (1280x720 JPEG to
  NV12) against the software decoder: Y 77.1 dB, UV 74.5 dB, max difference 1, and the engine interrupts advanced.
- **ProRes**: 10-frame 1080p NV16 encode decoded by ffmpeg, worst luma PSNR 66.4 dB. Hardware decode of a 1080p 422 HQ frame
  against the software decoder: Y 66.7 dB, UV 65.2 dB, max difference 1.
- **Video encode (AVE)**: three encodes passed, H.264 Baseline and H.264 and HEVC with B-frames. The MCTF pre-filter was not
  exercised.
- **AOP sensors**: all 6 IIO devices read live values. Ambient light 130 lux / 4790 K, lid angle 96°, accelerometer magnitude
  1.00 g at rest, gyro present.
- **Bluetooth**: the controller carries its factory address and is powered. A 10 s scan found 13 devices, and it stayed up
  through both runs. No device was paired or connected.
- **External display, USB-C to HDMI adapter**: `DP-2` is on an active CRTC. KWin extends the desktop onto it at 1920x1080@60
  (38 modes offered), and it stayed up through the hibernation and the sleep. The HDMI audio jack and ELD were present.
- **Stub**: the stub and system firmware both read 27.2.
- **Regression line**: 0 WARN/BUG/Oops, 0 failed units, 0 new kernel error lines against the previous boot. SELinux is not
  enabled.

## Owner checks on the same boot

The owner confirmed these by eye and ear on 2026-12-21, on the same boot and kernel.

- **External display**: the picture on the HDMI monitor through the USB-C to HDMI adapter is correct.
- **Speakers**: sound plays from the built-in speakers through speakerguardd v2 (6 amplifiers, the guard active).
- **Display audio**: sound plays from the HDMI monitor through the same adapter. Only stereo was tried.
- **MagSafe**: the charge LED is amber while charging and green once charging stops at the charge limit. The MagSafe supply
  reads online.
- **Battery and charge limit**: the end threshold is set to 80%, and a write of 85 read back as 85 before it was restored. With
  the charger online, the battery sits at 88% with 0 mA and status "Not charging", so charging stays stopped above the limit.
- **Touch ID**: the owner enrolled the right index finger through fprintd. On the sensor in the power key:
  - `fprintd-verify` returned `verify-match`;
  - `sudo` with no password available succeeded by fingerprint alone;
  - the locked Plasma screen (`loginctl lock-session`) unlocked by fingerprint, with the match logged 1 s before the session
    unlocked and no password entered.
- **Wi-Fi, Bluetooth and Force Click** work in daily use.

## Not covered or not passing

These rows were left untested on the board.

- **Video decode (AVD)**: not run. The decoder takes parsed slices, so a plain V4L2 M2M client cannot drive it.
- **SMC / thermal**: the SoC die zone reads 37–45 °C with its trips, but no cooling device is bound, because this board has no DT
  cooling map.
- **AES engine**: registered, but the kernel self-tests are off in this build.

## Observations on rows that already exist

- **Trackpad**: the feature test's Force Click strength readout is missing in this kernel. Force Click itself works, and the
  keyboard and trackpad work after every wake.
- **Wi-Fi**: 2 locally generated disconnects this boot. Their cause was not checked.
- **Speakers**: the feature test's automatic playback check failed. It played to the default sink, which was the HDMI output at
  the time. The owner check above covers the speakers.

# J516m (MacBook Pro 16" M3 Max 14-core) first results on Fedora 45, 2026-12-26

Reported by `@Retardded` in https://github.com/aurora-silicon/hardware-validation/issues/331.
Observations from one physical machine (`j516m`, T6034, 14 CPU / 30 GPU cores, Nov 2023).

## System

- MacBook Pro 16" M3 Max, 14 CPU / 30 GPU cores, Nov 2023 (`j516m`, `T6034`)
- Aurora Fedora Remix 45 (KDE, Wayland)
- Aura Stage 2 `1.0.0b23.3`, U-Boot `2026.07-aurora-src.20261223153824-ge4210`
- Kernels: installed `7.3.0-92.fc45.aurora`, test kernel `7.4.0-aurora22`
- Mesa `27.0.0-21.fc45.aurora` (benchmarks on `27.0.0-20`)

## `mac-check` output

```text
ROW before kernel=7.3.0-92.fc45.aurora.aarch64 mac=Apple MacBook Pro (16-inch, M3 Max, 14 CPU cores, Nov 2023) tree=installed loader=1.0.0b23.3 uboot=2026.07-aurora-src.20261223153824-ge4210 desktop=kwin_wayland
ROW before sound-devices=2 default-sleep=s2idle wifi=10/10 pings gpu=Apple M3 Max (G15C B1)
ROW after kernel=7.4.0-aurora22 mac=Apple MacBook Pro (16-inch, M3 Max, 14 CPU cores, Nov 2023) tree=from the kit loader=1.0.0b23.3 uboot=2026.07-aurora-src.20261223153824-ge4210 desktop=kwin_wayland
ROW start PASS failed-units=[] kernel-warnings=0 gpu=Apple M3 Max (G15C B1)
ROW sound-devices PASS same 2 as before
ROW wifi PASS 10/10 pings
ROW default-sleep now=s2idle before=s2idle
```

## Observations

- Built-in display: works on 7.3 and 7.4 (`kwin_wayland`).
- GPU: hardware accelerated (Borealis Vulkan, OpenGL 4.6, `G15C B1`). On 7.4 with Mesa `27.0.0-20`: `clpeak` 10.58 TFLOPS FP32 and 299.5 GB/s; `vkmark` 1080p ~11640; max 82 C, no thermal throttling observed.
- CPU: 7-Zip ~70700 MIPS on all cores.
- Speakers: `aurora-speaker-upgrade` (AID29, macOS 26B123 tuning) passed self-check on 7.4; audible playback confirmed clean by owner.
- Camera: `apple-isp` captured 15 non-black 1920x1080 NV12 frames (image quality not visually reviewed).
- Microphone: internal source recorded signal (mean -43 dB in a quiet room; audio quality not reviewed).
- Bluetooth: adapter powers on and 10 s scan discovers nearby devices (pairing and audio not tested).
- Battery/AC: reported; keyboard backlight LED device present.
- Touch ID: `fprintd-enroll` succeeded (`enroll-completed`); unlock/sudo not tested yet.
- Suspend: two immediate post-boot suspend attempts failed (`Some devices failed to suspend, or early wake event detected`); five-sleep test not run.
- Not tested: external displays, Thunderbolt/USB ports, five-sleep test.

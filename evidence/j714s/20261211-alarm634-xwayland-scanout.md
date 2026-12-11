# J714s Xwayland direct scanout on ALARM #634

The owner ran the CI-built `xorg-xwayland-aurora-24.1.15.aurora1-1` at `a6c2da8e92e3d0e27c1a97df59ff6c4a4c8b8f85` on J714s (M5 Pro). Both candidate arms used the same `7.3.0-m5-fast` boot, system Mesa and Proton, Hyprland direct scanout, and a 2560×1440 render preset.

Direct-scanout, frame and buffer checks passed. The candidate arms averaged 78.857 and 79.521 FPS, or 79.189 FPS combined, compared with 79.255 FPS across four controls. The first arm was 0.243 FPS below the planned per-arm range. Both arms had one off-direct-scanout sample in 47 and no GPU faults or thermal clamp. Across 2,533 buffer probes, the owner observed zero tiled buffers or probe errors. The installed package integrity was unchanged after the trial.

[Exact-package operator report](https://github.com/aurora-silicon/alarm-aurora/pull/634#issuecomment-7611588567) · [Exact package build](https://github.com/aurora-silicon/alarm-aurora/actions/runs/48702845762)

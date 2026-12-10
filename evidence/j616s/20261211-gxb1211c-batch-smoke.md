# J616s media, storage and sleep on the 96ebeedb integration trial

On J616s (M4 Pro) boot `1deda1fb`, source `96ebeedb71ba7d12f44aefdc09233eb6e062ce51` ran as `7.3.0-gxb1211c`. All 20 AV1 runs matched the reference, including 1,330 frame hashes across serial, concurrent and post-wake runs. Eight direct-read NVMe checksum checks passed. The PMU RTC woke the machine from three s2idle and two deep sleep cycles, all with zero failures. Bluetooth LE scans found devices after every wake, Vulkan compute passed after client termination and after sleep, and the direct ANE checks passed Add128 and all three MobileNet arms. The connected DP-2 and eDP panels were enumerated. Zero-filled PCM submits to the two listed external endpoints returned 1. The boot snapshot recorded the DCP undeclared-provider-clock error. The row ended Enforcing with zero failed units and zero warnings, bugs or oops in the matching kernel-message count.

This is an integrated multi-change row. It covers a non-T600x Linux #5393 plain-boot and runtime control, with no paired Thunderbolt dock exercised. The measurements apply to the combined build.

The operator verified saved reboot `7e1950a1` on `876e1144deec` with Stage 2 `729b55db`. The before and after saved-boot receipts matched byte for byte, and the operator released both aliases.

After the trial lease was released, CAMERA-CAL repeated the saved-camera check on Linux `876e1144deec` at boot `7e1950a1`. ISP firmware and compatibility reported 27.2.0. The null-sink stream delivered 12/12 NV12 buffers, with one 19×17 8-bit per-unit grid, one NVM colour-shading preparation and one acknowledged tuning upload. The saved boot was unchanged with zero failed units when both aliases were released. This camera receipt is from the restored saved kernel. The optical A/B remains open.

The saved camera receipt is `traces/camera/20261127-cal/20261211-j616s-post-96ebeedb-saved-camera.txt`.

The GX-ROWS Linux #3324 report links the 40-client Vulkan teardown, 15 terminated compute jobs, and passing compute checks before termination, after termination and after sleep. Submission dependency counts were unverified. [GPU owner result](https://github.com/aurora-silicon/linux/pull/3324#issuecomment-7601356980)

Lab evidence is retained in `traces/kernel/20261211-gx-b1211c/j616s-gx-96ebeedb/`. [Integration artifact](https://github.com/aurora-silicon/cloud-build/actions/runs/48621933294/artifacts/16455382760) · [Linux #5393](https://github.com/aurora-silicon/linux/pull/5393)

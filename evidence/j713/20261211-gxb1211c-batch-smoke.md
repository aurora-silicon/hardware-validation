# J713 media, storage and sleep on the 96ebeedb integration trial

On J713 (M4) boot `c12f2269`, source `96ebeedb71ba7d12f44aefdc09233eb6e062ce51` ran as `7.3.0-gxb1211c`. All 20 AV1 runs matched the reference, including 1,330 frame hashes across serial, concurrent and post-wake runs. Eight direct-read NVMe checksum checks passed. All three s2idle cycles incremented the success counter with zero failures, Bluetooth LE scans found devices after every wake, and Vulkan compute passed after client termination and after wake. The direct ANE checks passed Add128 and all three MobileNet arms. Both zero-filled external PCM submits returned success. The row ended Enforcing with zero warnings, bugs or oops in the matching kernel-message count. The trial reported one failed unit, `geoclue.service`.

This is an integrated non-T600x Linux #5393 boot and runtime control. The internal display was active and no paired Thunderbolt dock was exercised.

The operator verified saved reboot `dc041397` on `3ab95c81a636` with Stage 2 `84829e36`. The before and after saved-boot receipts matched byte for byte, and the operator released both aliases.

After the trial lease was released, CAMERA-CAL repeated the saved-camera check on Linux `3ab95c81a636` at boot `dc041397`. ISP firmware and compatibility reported 27.2.0. The null-sink stream delivered 12/12 NV12 buffers, with one 19×17 8-bit per-unit grid, one NVM colour-shading preparation and one acknowledged tuning upload. The saved boot was unchanged with zero failed units when both aliases were released. This camera receipt is from the restored saved kernel. The optical A/B remains open.

The saved camera receipt is `traces/camera/20261127-cal/20261211-j713-post-96ebeedb-saved-camera.txt`.

Lab evidence is retained in `traces/kernel/20261211-gx-b1211c/j713-gx-96ebeedb/`. [Integration artifact](https://github.com/aurora-silicon/cloud-build/actions/runs/48621933294/artifacts/16455382760) · [Linux #5393](https://github.com/aurora-silicon/linux/pull/5393)

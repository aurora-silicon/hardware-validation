# J473 smoke on the 96ebeedb integration trial

On J473 (M2) boot `6ea692f9`, source `96ebeedb71ba7d12f44aefdc09233eb6e062ce51` ran as `7.3.0-gxb1211c`. Plain HDMI stayed connected at 1920×1080. Eight direct-read NVMe checksum checks passed, all three s2idle cycles incremented the success counter with zero failures, Bluetooth LE scans returned devices after every wake, and Vulkan compute passed both after client termination and after wake. Two zero-filled HDMI/DisplayPort PCM submits returned success. The row ended Enforcing with zero failed units and zero warnings, bugs or oops in the matching kernel-message count. The boot snapshot also recorded two DCP service-match errors.

The hardware AV1 pipeline stopped before producing a raw frame in all 20 attempts. J473's saved T8112 codec menu covers H.264, HEVC and VP9. The harness's missing-output comparison provides no AV1 frame-integrity result. The ANE follow-up also skipped execution because no ABI 3 node was available. As a Linux #5393 non-T600x control, this covers plain boot and the exercised smoke paths. The display was attached via HDMI and no two-display Thunderbolt dock was exercised.

The operator verified saved reboot `8beb145f` on `a83e69cc592b` with Stage 2 `8d2191a4`. The before and after saved-boot receipts matched byte for byte, and the operator released both aliases.

GX-ROWS reports that a 10 Gb/s USB-C UAS SSD enumerated at SuperSpeed Plus Gen 2x1 at boot and after each of the three s2idle wakes. The integrated USB driver matches Linux #5516 `bafd6026ddc4` byte for byte. The J473 T8112 result is a peer control. The affected T8103 SuperSpeed path remains open. [USB-C owner result](https://github.com/aurora-silicon/linux/pull/5516#issuecomment-7601356367)

Lab evidence is retained in `traces/kernel/20261211-gx-b1211c/j473-gx-96ebeedb/`. [Integration artifact](https://github.com/aurora-silicon/cloud-build/actions/runs/48621933294/artifacts/16455382760) · [Linux #5393](https://github.com/aurora-silicon/linux/pull/5393)

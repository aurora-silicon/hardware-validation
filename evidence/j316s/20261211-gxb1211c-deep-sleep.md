# J316s sleep and storage on the 96ebeedb integration trial

The J316s M1 Pro trial boot `c8670895` ran Linux source `96ebeedb71ba7d12f44aefdc09233eb6e062ce51` as `7.3.0-gxb1211c`. Eight direct-read NVMe checksum checks passed. Three s2idle and three deep-sleep RTC cycles returned successfully, with zero suspend failures. Bluetooth LE scans found devices after each wake, and Vulkan compute passed after client termination and after sleep. Both zero-filled external PCM submits returned success. The run ended Enforcing with zero failed units and zero kernel warnings, bugs or oops in the row's counters. The separate kernel-error snapshot had no entries.

Both reviewed Linux #5380 files are byte-identical to `78e555c50e29` in the tested integration. The fresh trial's first deep sleep and both repetitions woke. The integrated `dwc3-apple.c` also matches Linux #5516 at `bafd6026ddc4`. This J316s is T6000, while that reset is scoped to T8103. The J316s trial inventoried zero USB roots and zero downstream devices, leaving the T8103 SuperSpeed and J316s known-good fixture checks open.

The AV1 attempts stopped before raw output. The ANE probe skipped execution because the expected ABI 3 node was absent.

The operator verified saved reboot `566e4064` on `a83e69cc592b` with Stage 2 `0a36942a`. The before and after receipts matched byte for byte, the production GRUB configuration was restored, and both aliases were released. The trial reported zero connected display outputs, leaving the requested HDMI-attached control outstanding.

Lab evidence is retained in `traces/kernel/20261211-gx-b1211c/m1pro-gx-96ebeedb/`. [Integration artifact](https://github.com/aurora-silicon/cloud-build/actions/runs/48621933294/artifacts/16455382760) · [Linux #5380](https://github.com/aurora-silicon/linux/pull/5380) · [Linux #5516](https://github.com/aurora-silicon/linux/pull/5516)

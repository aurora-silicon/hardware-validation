# J873g USB4 NVMe s2idle verification for Linux #5588

The contributor tested Linux head `a8f3c6a5fbbe3f517aeed38084fec611985851ff` on J873g (M6, T8152) with a USB4 PCIe NVMe enclosure. The reported Edge baseline `8a8ef56f` disabled the NVMe device after a timeout on its first s2idle cycle.

The exact candidate matched the reference SHA-256 for a 16 MiB direct read before and after each of three consecutive s2idle cycles. The 10-second sleeps took 12.8, 12.7 and 12.9 seconds wall time. The contributor reported no NVMe timeouts, resets or kernel warnings or oopses. Wi-Fi associated and all eight Vulkan API smoke cases passed after the cycles, with zero GPU faults. The saved kernel was restored.

[J873g contributor report](https://github.com/aurora-silicon/linux/pull/5588#issuecomment-7605241520)

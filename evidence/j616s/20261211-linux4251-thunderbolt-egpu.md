# J616s Thunderbolt eGPU verification for Linux #4251

The contributor tested exact Linux `ca93ce1642870328a67434c60e2f697244689ae9` on J616s (M4 Pro, T6040) with a Thunderbolt-connected GeForce GTX 1080.

The contributor reports that the tunnel exposed the full 42-bit IOVA window. Nouveau probed successfully, and the run recorded zero DART interrupts or faults. NVK vkmark scored 2,988 at 1080p and 5,545 at 800 × 600.

[J616s contributor report](https://github.com/aurora-silicon/linux/pull/4251)

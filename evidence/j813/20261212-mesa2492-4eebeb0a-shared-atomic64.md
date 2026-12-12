# J813 shared 64-bit atomics at 32 KiB

The [Mesa #2492 contributor](https://github.com/aurora-silicon/mesa/pull/2492) tested [4eebeb0a3866](https://github.com/aurora-silicon/mesa/commit/4eebeb0a3866fa548a765017cf589abc865a169d) on G17G C0 with kernel `7.3.0-aurora-j813-mlvnr+` and shader caching disabled.

The 32 KiB compute probe exercised the overflow lock for shared 64-bit atomics with no descriptor sets, push constants or read-only data. The contributor reported bit-exact results and no GPU faults in the kernel log.

All 650 supported Vulkan CTS cases passed across smoke (8), basic compute (82) and atomic operations (560). The atomic suite had 480 unsupported cases.

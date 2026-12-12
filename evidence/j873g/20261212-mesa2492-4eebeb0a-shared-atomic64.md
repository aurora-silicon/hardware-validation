# J873g shared 64-bit atomics at 32 KiB

The [Mesa #2492 contributor](https://github.com/aurora-silicon/mesa/pull/2492) tested [4eebeb0a3866](https://github.com/aurora-silicon/mesa/commit/4eebeb0a3866fa548a765017cf589abc865a169d) on G18G B1 with kernel `7.3.0-aurora-j873-ave+`, assertions enabled and shader caching disabled.

The compute probe used 32 KiB of shared memory with no descriptor sets, push constants or read-only data. The root uniform range count went from zero at `a63c13eb3a8` to one. Both contention runs (256 × 200 and 1024 × 50) matched the expected results bit for bit.

All 420 supported Vulkan CTS cases passed across smoke (8), basic compute (80) and atomic operations (332). Two basic compute and 708 atomic cases were unsupported. The contributor reported no GPU faults in the kernel log.

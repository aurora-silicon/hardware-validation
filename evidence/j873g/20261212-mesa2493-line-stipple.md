# J873G Vulkan line stipple results for Mesa #2493

On 2026-12-12 the [contributor reported](https://github.com/aurora-silicon/mesa/pull/2493#issuecomment-7644877239) that all 61 supported Vulkan CTS rasterization stipple cases passed on J873G (G18G B1) with [Mesa 92bbbaaba11b](https://github.com/aurora-silicon/mesa/commit/92bbbaaba11b8c62e11b5c5ce0e116ba7d9c9132). This revision snapshots the grid counts before the workgroup barrier.

With the shader cache disabled, the direct and indirect four-instance probes both produced the expected `0x5555` mask on every row. The indirect heap refusal drew zero pixels. The overflow probes passed and the contributor reported zero GPU faults. The assertion-enabled build also passed `hk_line_stipple_test`. The direct overflow probes returned `VK_ERROR_OUT_OF_DEVICE_MEMORY` at both tested counts.

The [original report](https://github.com/aurora-silicon/mesa/pull/2493) also records 61 supported cases passing on [the earlier revision](https://github.com/aurora-silicon/mesa/commit/06fca3b22a40fa7b86424b447ee2785a6ca58241). The revised result above comes from the contributor’s separate rerun. Neither report specifies a kernel version.

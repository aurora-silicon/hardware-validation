# Borealis compute checks on the M4 MacBook Air

J713, G16G B0, 12 December 2026. Fedora 45, kernel `3ab95c81a636`, Aura `dev-b93a92cf49ae`. The driver came from a per-process overlay on the same saved boot. The Vulkan device and loaded driver revision were checked for each version. SELinux remained enforcing with zero failed units, no pending boot entry and no new GPU errors or denials in the kernel log.

## Method

Each of eight blocks ran the parent, change, change and parent in fresh processes. Each process discarded four warmups and kept 20 GPU timestamp differences around a dispatch. The device reports 64 valid bits and a 1 ns timestamp period. Each column below gives the median of 40 samples in that block. The paired change is the median of eight within-block percentage changes. Code generation was inspected in separate runs with shader caching disabled. These are results for the individual shaders.

Both timed kernels used storage buffers at bindings 1 and 2, push words `[8, 2, 4]` and 8,192 workgroups. Each process compared 524,288 results against a CPU implementation of the index of the highest set bit, including zero and powers of two. All 524,288 padding words stayed at `0xdeadcafe`. The input at index i is i times `0x9e3779b9` modulo 2³², with indices 1 through 32 replaced by successive powers of two.

## [Divergent loads](https://github.com/aurora-silicon/mesa/issues/1535)

[Parent 3ab444daa2d0](https://github.com/aurora-silicon/cloud-build/actions/runs/48924108254) and [merge 89540a058277](https://github.com/aurora-silicon/cloud-build/actions/runs/48924132057) bracket [PR 1705](https://github.com/aurora-silicon/mesa/pull/1705).

In a group of 64 threads, each global index x reads the width w from `src[push[1]]`. Eight separate guards use `((x + k) & 7) < w` for k from 0 through 7. Each taken arm contributes `src[(x ^ ((w - 2) << k)) & 524287]` to a bitwise OR. Here w is 2, so each invocation takes two arms and the result is the original input.

The eight guarded loads and their outer branch became straight-line code. The main shader went from 111 to 70 instructions, with 7 versus 27 registers. Both retained 1,024 threads, zero scratch and zero spills. The main binary SHA-256 prefixes were `ceb0ba7dae55` and `cd72454bf24c`. The preamble stayed identical. With DontFlatten on each selection, both drivers retained all eight branches and emitted the same main binary (`11a115a301f4`). Four-guard, coherent, shared-memory, tiled and push-only controls also passed readback.

## [Global stores](https://github.com/aurora-silicon/mesa/issues/1543)

[Parent e692c5ee3eae](https://github.com/aurora-silicon/cloud-build/actions/runs/48921771636) and [merge 4726b8197c24](https://github.com/aurora-silicon/cloud-build/actions/runs/48921771685) bracket [PR 1701](https://github.com/aurora-silicon/mesa/pull/1701).

Each group has eight invocations. Each invocation loops to `push[0]`, reading and writing the same element at `8*x + push[1] - 2 + i`. The unrolled loop and its tails changed from 15 scalar store instructions to five stores of widths 4, 4, 4, 2 and 1. Instruction count went from 232 to 222. Both retained 23 registers, 1,024 threads and zero spills. The main binary hashes start with `704ac329af28` and `f4cd09630d54`.

The straight-line, mixed-order and mutable-read controls produced byte-identical main and preamble binaries across versions. In the mutable case each invocation wrote byte 0, read a data-dependent byte and wrote byte 1 from the read value plus 37. Bit 24 of the input was clear, selecting byte 0. The high two bytes retained the sentinel. All 40 processes, including the eight diagnostics, passed output and padding checks.

## GPU time in nanoseconds

| Block | Loads parent | Loads merge | Stores parent | Stores merge |
|---|---:|---:|---:|---:|
| 1 | 129958.5 | 71896 | 91625 | 62812.5 |
| 2 | 129792 | 72604 | 91562.5 | 60417 |
| 3 | 129896 | 71750 | 91542 | 62666.5 |
| 4 | 130313 | 71604.5 | 91625 | 60125 |
| 5 | 129875 | 71625 | 91437.5 | 60250 |
| 6 | 129750 | 71791 | 91833.5 | 60270.5 |
| 7 | 129750 | 71666.5 | 91542 | 60208 |
| 8 | 130042 | 71750 | 91583 | 60166 |
| Pooled median | 129834 | 71708 | 91583.5 | 60250 |

The paired median GPU time fell 44.76% for the divergent loads and 34.17% for the runtime loop.

## [Uniform DMA control](https://github.com/aurora-silicon/mesa/issues/1536)

The parent `9d04c26f98d9` and [PR 1702](https://github.com/aurora-silicon/mesa/pull/1702) head `43155e812215` produced identical main binaries for each guard shape, even with a live texel buffer size query. Both had a 15-instruction preamble. All 68 processes matched 32,768 words and preserved 32,768 padding words. This control did not exercise the no-preamble path.

[Prior board receipt](https://github.com/aurora-silicon/mesa/pull/2270) · [Previous GPU notes](https://github.com/aurora-silicon/hardware-validation/blob/4b6fc1f6c767141a5e5286240db042eb01c9e657/status/j713.yml)

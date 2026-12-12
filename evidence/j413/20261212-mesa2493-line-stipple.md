# J413 Vulkan line stipple results for Mesa #2493

On 2026-12-12 the [lab comparison](https://github.com/aurora-silicon/mesa/pull/2493#issuecomment-7644650644) used [Mesa 06fca3b22a40](https://github.com/aurora-silicon/mesa/commit/06fca3b22a40fa7b86424b447ee2785a6ca58241) and control `4c4d605e5b20` on J413 (G14G B0) with kernel `7.3.0-38bfb6b2bd37-48750247646.1-aurora-edge`. Each process selected its own Borealis build. The driver IDs in the two logs match the intended revisions.

The two retained logs show three pipeline filters matching 48 cases apiece. Each build reported all 144 cases unsupported. A further rasterization filter for `lines*` matched zero cases. The linked summary also lists 36 rasterization passes out of 216 cases, but those results are absent from both retained logs. Treat that count as unverified until the matching capture is available. No successful stipple execution is established by this pair.

The kernel log line count stayed unchanged in both runs. These measurements predate [the grid snapshot change](https://github.com/aurora-silicon/mesa/commit/92bbbaaba11b8c62e11b5c5ce0e116ba7d9c9132). The [later contributor tests](https://github.com/aurora-silicon/mesa/pull/2493#issuecomment-7644877239) cover J813 and J873g.

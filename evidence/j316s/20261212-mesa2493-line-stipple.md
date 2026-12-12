# J316S Vulkan line stipple results for Mesa #2493

On 2026-12-12 the [lab comparison](https://github.com/aurora-silicon/mesa/pull/2493#issuecomment-7644650644) used [Mesa 06fca3b22a40](https://github.com/aurora-silicon/mesa/commit/06fca3b22a40fa7b86424b447ee2785a6ca58241) and control `4c4d605e5b20` on J316S (G13S C0) with kernel `7.3.0-8b06c2bae9f9-48687699427.1-aurora-edge`. Each process selected its own Borealis build. The driver IDs in the two logs match the intended revisions.

On each build, the 36 passing cases came from the `no_stipple` group. Its remaining 80 cases and all 100 cases across the three active stipple groups were unsupported. Both builds therefore had 36 passes, 180 unsupported cases and zero failures. This comparison covers the path with stippling disabled.

The kernel log line count stayed unchanged in both runs. These measurements predate [the grid snapshot change](https://github.com/aurora-silicon/mesa/commit/92bbbaaba11b8c62e11b5c5ce0e116ba7d9c9132). The [later contributor tests](https://github.com/aurora-silicon/mesa/pull/2493#issuecomment-7644877239) cover J813 and J873g.

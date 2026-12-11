# J713 forced-spill comparison for Mesa #2414

The owner compared Mesa `206bcdea0af0f91d0a9f827a58473a47a1b8e065` against `6f1dc33d86770beb26d7ddaf6255226d2cb6782d` with Fedora 45 release overlays on J713 (M4, G16G) and Edge `7.3.0-3ab95c81a636`. Both arms used `AGX_MESA_DEBUG=spill`.

Across 5,564 cases, the base had 4,169 passes, 14 failures and 1,381 unsupported. The candidate had 4,182 passes, one failure and 1,381 unsupported, with no GPU firmware crashes. All 12 targeted 64-bit vec4 subgroup broadcast cases went from fail to pass.

Two framebuffer vec3 cases are tracked separately. The signed case failed on both arms in the sweep. The unsigned case failed on the base only in the sweep and failed three of five times on the base and five of five on the candidate in isolated repeats. These small repeat counts leave the unsigned comparison unresolved. Default settings on J713 and the native J700 candidate row are still due.

[Exact-head J713 report](https://github.com/aurora-silicon/mesa/pull/2414#issuecomment-7610376928) · [Separate vec3 issue](https://github.com/aurora-silicon/mesa/issues/2415)

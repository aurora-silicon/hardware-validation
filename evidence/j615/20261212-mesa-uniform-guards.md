# Uniform DMA guard controls on the M3 MacBook Air

J615, G15G, 12 December 2026. Fedora 45, kernel `923daa93ee74`, Aura `dev-b93a92cf49ae`. I compared [the parent](https://github.com/aurora-silicon/cloud-build/actions/runs/47518488368) and [the head](https://github.com/aurora-silicon/cloud-build/actions/runs/47513046726) of [Mesa PR 1702](https://github.com/aurora-silicon/mesa/pull/1702) using temporary Borealis overlays on one saved boot.

All eight process runs matched 32,768 reference results and preserved 32,768 padding words. Each process used 512 groups of 64 invocations. A signed outer guard controlled the read of a uniform limit of 951. Both variants used a 16-byte uniform descriptor. The biased variant admitted 32,640 invocations to the outer arm and the balanced variant admitted 16,384. Both selected the same inner range of indices 128 through 1078. A size query on a 32,768-element R32_UINT view contributed to the result outside the guard.

| Revision | Texel view | Biased SHA-256 prefix | Balanced SHA-256 prefix | Preamble instructions |
|---|---|---|---|---:|
| 9d04c26f98d9 | Uniform | bf8fb93f0e34 | 87e773606f7b | 15 |
| 43155e812215 | Uniform | bf8fb93f0e34 | 87e773606f7b | 15 |
| 9d04c26f98d9 | Storage | bf8fb93f0e34 | 87e773606f7b | 15 |
| 43155e812215 | Storage | bf8fb93f0e34 | 87e773606f7b | 15 |

The table hashes the main program bytes reported by the compiler. All preambles had SHA-256 prefix `21008153917e`. Neither size query caused a fallback. The live no-preamble path in [Mesa issue 1536](https://github.com/aurora-silicon/mesa/issues/1536) remains unmeasured. No new kernel GPU errors or denials were logged. Boot, default kernel, SELinux enforcing and zero failed units were unchanged after cleanup.

[Prior board receipt](https://github.com/aurora-silicon/mesa/pull/2126#issuecomment-7644042502) · [Previous GPU notes](https://github.com/aurora-silicon/hardware-validation/blob/c954d9663234ba90eb227332cd466c70970841a3/status/j615.yml)

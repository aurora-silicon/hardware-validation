# Original uniform guard and storage length control on M3

J615, G15G C0, Fedora 45, kernel `923daa93ee74`, Aura `dev-b93a92cf49ae`, 12 December 2026. For [Mesa 1536](https://github.com/aurora-silicon/mesa/issues/1536) I ran the [standalone UBO test](https://gist.github.com/RyanTheTide/7036c98b484b3e5947c31b64784eefb2) and a variant that also XORs the input SSBO length into the output. The latter uses SPIR-V `OpArrayLength` on member zero of the input block. The expected length is 65,536 words.

The two hosted Borealis overlays [9d04c26f98d9](https://github.com/aurora-silicon/cloud-build/actions/runs/47518488368) and [43155e812215](https://github.com/aurora-silicon/cloud-build/actions/runs/47513046726) ran in separate processes on the same boot. I verified driver identity and disabled shader caching. All eight runs matched 32,768 results and preserved 32,768 padding words each. The UBO limit was 951. The outer guard was true for 32,640 invocations in the biased case and 16,384 in the balanced case.

The two revisions matched byte for byte within every row. The table shows SHA-256 prefixes for the compiler's main and preamble programs.

| Test | Guard | Main | Preamble | Preamble instructions |
|---|---|---|---|---:|
| UBO | biased | 8d106a6811e6 | ef78c6582f44 | 11 |
| UBO | balanced | 6b6ace20e8cd | ef78c6582f44 | 11 |
| UBO and length | biased | bf8fb93f0e34 | 7c0949b48556 | 14 |
| UBO and length | balanced | 572ab3a21b1d | 7c0949b48556 | 14 |

Together with the [earlier uniform and storage texel tests](https://github.com/aurora-silicon/hardware-validation/blob/87a409f8fb8077e16c81dc0be64aa5af811b1935/evidence/j615/20261212-mesa-uniform-guards.md), these controls show that all four variants retain a compute preamble on this system. The [post-DMA select pass](https://github.com/aurora-silicon/mesa/blob/43155e812215374e459a4f362404b35f8fd466b9/src/asahi/compiler/agx_compile.c#L22720-L22731) requires a shader compiled without one. No paired performance comparison was made for these controls.

The temporary files were removed. The boot ID and saved default matched before and after, the next entry was empty, SELinux remained enforcing, zero units failed and no new kernel GPU errors or denials appeared.

[Prior board receipt](https://github.com/aurora-silicon/hardware-validation/blob/main/evidence/j615/20261212-mesa-uniform-guards.md) · [Previous GPU notes](https://github.com/aurora-silicon/hardware-validation/blob/d5197d4159638e3cb5e40d2f98cd45e5f3d51d11/status/j615.yml)

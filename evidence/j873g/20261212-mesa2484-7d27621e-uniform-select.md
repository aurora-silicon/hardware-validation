# J873g uniform selects on G18G

The [contributor's interleaved J873g runs](https://github.com/aurora-silicon/mesa/pull/2484#issuecomment-7643139486) compare the baseline, the original patch and the [revised Mesa build](https://github.com/aurora-silicon/mesa/commit/7d27621ee30258f25bbb7aa55d48de1a5eab6911). Shader caching was disabled. Each row below uses the nine published pairs for that revision. Negative deltas mean the shader ran faster. Deltas are medians of individual differences at the published precision.

| Shader | Mesa revision | Median time (ms) | Paired delta (ms) | Faster / tied / slower |
| --- | --- | ---: | ---: | ---: |
| Compute sRGB clamp | d7b4177925e9 | 3.949 | +0.242 | 1 / 0 / 8 |
| Compute sRGB clamp | 7d27621ee302 | 3.707 | 0.000 | 4 / 1 / 4 |
| Compute integer select | 7d27621ee302 | 3.734 | -0.282 | 9 / 0 / 0 |
| Fragment sRGB clamp | 7d27621ee302 | 1.447 | -0.043 | 8 / 0 / 1 |
| Fragment PBR tonemap | 7d27621ee302 | 5.935 | -0.515 | 9 / 0 / 0 |

The revised build skipped floating-point compare-select constant promotion in compute shaders. The prior compute clamp slowdown disappeared in this sample. The other three workloads retained a lower median time.

The contributor also ran an assertion-enabled build at the revised commit. All 2,485 compiler tests passed, 2,700 uniform-select results matched and 731 supported Vulkan CTS cases passed (27 conditionals, 624 loops, 80 basic compute). The contributor reported zero GPU faults. These results cover the tested workloads on this Mac.

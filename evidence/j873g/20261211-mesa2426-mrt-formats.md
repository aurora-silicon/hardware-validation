# J873g mixed-format MRT results for Mesa #2426

The contributor compared Mesa head `a4fe3c24c6fb4c09b7670140fa70f43feb6f76fa`
with base `a62e6fd395a56579233fdbf7b58946bfe53ad544` on J873g with G18G
B1. Both builds used the release configuration with assertions disabled.
The 50 selected Vulkan CTS cases included eight API smoke cases and 42
dual-source blend cases with multiple color attachments.

| Build | Pass | Fail | Unsupported |
| --- | ---: | ---: | ---: |
| Baseline | 24 | 17 | 9 |
| Candidate | 41 | 0 | 9 |

The contributor reported 17 fail-to-pass changes, zero regressions and
zero GPU faults or kernel errors. Five focused unit suites passed. The
improved cases covered SNORM, sRGB, 16-bit normalized and swizzled packed
color attachments.

[Contributor's exact-head test report](https://github.com/aurora-silicon/mesa/pull/2426)

## Exact-head six-target STORE readback

J873g passed the focused STORE probe at `319802cba1e4071cc12d884258c3814a134abf77`
on kernel `7.3.0-aurora-j873-ave+ #1` using a release build. The author
reported exact pixel readback on all six attachments. The two 16-bit
normalized attachments used selector `0x95` and `IMGWBLK` field 29 set to 4.

| Target | Format | Exact pixel readback |
| --- | --- | --- |
| RT0 | R8G8B8A8_UNORM | (64, 128, 191, 255) |
| RT1 | R16G16_UNORM | (16384, 49151) |
| RT2 | R16G16_SNORM | (-16384, 16384) |
| RT3 | R8G8_SNORM | (-64, 64) |
| RT4 | R16G16_SFLOAT | (1.50, -2.25) |
| RT5 | R8G8_UINT | (42, 200) |

All five unit suites and 11 CTS spot checks passed, with zero reported
GPU faults or kernel errors. The contributor also reported a separate
50-case A/B on pre-merge tip `27eb971cc283`, with 41 passes, zero
failures and nine unsupported compared with 24 passes, 17 failures and
nine unsupported on `a62e6fd395a5`.

[Exact-head author receipt](https://github.com/aurora-silicon/mesa/pull/2426#issuecomment-7616328780) ·
[Hosted Asahi](https://github.com/aurora-silicon/mesa/actions/runs/48754794350/job/149879350874)

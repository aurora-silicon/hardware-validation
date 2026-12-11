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

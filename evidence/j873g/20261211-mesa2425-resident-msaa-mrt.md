# J873g resident MSAA MRT results for Mesa #2425

The author compared Mesa head `536003c616b63ea04eca2fe1373257b6c649f83b`
with base `a62e6fd395a56579233fdbf7b58946bfe53ad544` on J873g with G18G
B1. Both were release builds with assertions disabled. The selected 782
Vulkan CTS cases included 2x and 4x multisample paths through monolithic
pipelines, linked libraries and shader objects.

| Build | Pass | Fail | Unsupported |
| --- | ---: | ---: | ---: |
| Baseline | 8 | 580 | 194 |
| Candidate | 540 | 48 | 194 |

The author reported 532 fail-to-pass changes, zero regressions and zero
GPU faults or kernel errors. Nine focused tests passed, including the
new mixed-format and eight-target background and fragment epilog cases.

[Author hardware and unit-test report](https://github.com/aurora-silicon/mesa/pull/2425)

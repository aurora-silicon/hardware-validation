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

## RGB565 guard follow-up

The author repeated the same J873g tests on replacement head
`b75a56d7f4e1c5898efcc2bee6e74966c6bb17c5` against the same base. All
nine focused unit suites passed. The candidate again recorded 540 passes,
48 failures and 194 unsupported cases, with 532 fail-to-pass changes,
zero regressions and zero GPU faults. Hosted Asahi passed 485 tests,
including the compiler suite containing the RGB565 guard cases, with two
skips and zero failures.

[Replacement hardware report](https://github.com/aurora-silicon/mesa/pull/2425#issuecomment-7615269397) ·
[Replacement hosted Asahi](https://github.com/aurora-silicon/mesa/actions/runs/48748563974)

## Focused RGB565 and BGR565 blend comparison

The author separately compared base `a62e6fd395a5` and exact replacement
`b75a56d7f4e1c5898efcc2bee6e74966c6bb17c5` on J873g. All 4,096 output
pixels matched bit for bit in each of the four format and sample-count
combinations (RGB565 and BGR565 at 2x and 4x). The compiled epilogs showed
the widened destination loads and aligned stores. The contributor reported
zero new GPU errors and identical outcomes across 28 additional focused
CTS cases.

[Focused blend and CTS report](https://github.com/aurora-silicon/mesa/pull/2425#issuecomment-7615680056)

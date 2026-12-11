# J873g ordered sample coverage after depth and stencil

The contributor tested Mesa `5d30d06546c955b721846f5c613d532890217553`
on J873g G18G B1 with kernel `7.3.0-aurora-j873-ave+`. The 3,382
Vulkan multisample CTS cases covered monolithic pipelines, fast-linked
and graphics libraries, and unlinked SPIR-V shader objects.

| Build | Pass | Fail | Unsupported |
| --- | ---: | ---: | ---: |
| Baseline `d84e12087d6` | 911 | 550 | 1921 |
| Candidate `5d30d06546c9` | 1433 | 28 | 1921 |

The contributor reported 522 additional passes, zero regressions and
zero GPU faults. All five native unit suites passed, including the
test that retains separate sample-mask reads across a depth/stencil
store.

[Exact candidate report](https://github.com/aurora-silicon/mesa/pull/2432) ·
[Independent review](https://github.com/aurora-silicon/mesa/pull/2432#pullrequestreview-6296915061)

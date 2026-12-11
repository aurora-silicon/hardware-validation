# J873g leading depth export in broadcast multisample MRT

The contributor tested Mesa `b440ce9b29d9ecadeaf28b68532f47cb7a970764`
on J873g G18G B1 with kernel `7.3.0-aurora-j873-ave+`. The 610 Vulkan
CTS cases exercised 2x/4x render passes and dynamic rendering, including
primary and secondary command buffers and graphics pipeline libraries.

| Build | Pass | Fail | Unsupported |
| --- | ---: | ---: | ---: |
| Baseline `7229875d7df3` | 491 | 79 | 40 |
| Candidate `b440ce9b29d9` | 545 | 25 | 40 |

The contributor reported 54 additional passes, zero regressions and
zero GPU faults. All five native unit suites passed, including the
two-target broadcast epilog with leading depth export at 2x and 4x.
The measured baseline precedes the PR base `d84e12087d60`.

[Exact candidate report](https://github.com/aurora-silicon/mesa/pull/2431) ·
[Independent review](https://github.com/aurora-silicon/mesa/pull/2431#pullrequestreview-6296857065)

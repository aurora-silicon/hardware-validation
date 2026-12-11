# J873g multisample depth and stencil export

The contributor tested Mesa `5a1927c112d4f6e24330c6c17375e87e715d367b`
on J873g G18G B1 with kernel `7.3.0-aurora-j873-ave+`. The 226-case
Vulkan CTS set covered multisampled render-to-single-sampled,
stencil export, and stencil and combined depth/stencil render-pass
cases at 2x and 4x.

| Build | Pass | Fail | Unsupported |
| --- | ---: | ---: | ---: |
| Baseline `7229875d7df3` | 34 | 48 | 144 |
| Candidate `5a1927c112d4` | 46 | 36 | 144 |

The contributor reported 12 additional passing cases, zero regressions,
zero GPU faults and five passing native unit suites. The baseline
precedes the PR base `d84e12087d60`, so the A/B measures the supplied
candidate against that earlier commit.

[Exact candidate report](https://github.com/aurora-silicon/mesa/pull/2430) ·
[Independent review](https://github.com/aurora-silicon/mesa/pull/2430#pullrequestreview-6296792955)

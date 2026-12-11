# J873g logical-render-target load order in Mesa #2428

The author compared release builds on J873g G18G B1 with kernel
`7.3.0-aurora-j873-ave+ #1`. The candidate was Mesa
`8920f78fd39025e810007c450cc83d696e209b45`, based on
`7229875d7df3ce75eed08b51cc1fd79b5fcf3258`, with assertions disabled.

The selected Vulkan CTS set comprised eight API smoke cases and 2,678
multisample cases through monolithic, fast-linked-library and unlinked
SPIR-V shader-object paths. The set excluded 8x through 64x cases.

| Build | Pass | Fail | Unsupported |
| --- | ---: | ---: | ---: |
| Baseline | 703 | 766 | 1217 |
| Candidate | 919 | 550 | 1217 |

All five focused unit suites passed, including reordered loads in the
three-target 2x epilog. The author reported 216 additional CTS passes,
zero regressions, zero new GPU faults and zero kernel errors.

A separate source review found that the new order check also accepts
a reordered sparse epilog whose per-partition emitter can load before
acquiring the corresponding shared read class. The author run covers
its stated case set. The source finding remains open on this revision.

[Author report](https://github.com/aurora-silicon/mesa/pull/2428) ·
[Source review](https://github.com/aurora-silicon/mesa/pull/2428#pullrequestreview-6296510200)

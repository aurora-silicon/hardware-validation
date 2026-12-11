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

## Replacement-head J873g CTS repeat

On exact replacement `fb317ab005b56e3f6852c0044100df9e63e66daf`, all five
native unit suites passed. The author reported 911 passes, 550 failures
and 1,921 unsupported across 3,382 multisample CTS cases, matching the
original head on that case set, with zero regressions and zero GPU
faults. This set includes monolithic, fast-linked-library,
graphics-library and unlinked SPIR-V shader-object paths.

The replacement restricts reordered loads to the combined-acquire path.
The published repeat gives CTS totals. The requested unused-target
sparse pixel comparison has yet to be identified in the receipt.

[Exact replacement hardware report](https://github.com/aurora-silicon/mesa/pull/2428#issuecomment-7616744991) ·
[Exact replacement review](https://github.com/aurora-silicon/mesa/pull/2428#pullrequestreview-6296551627)

## Focused dense and sparse J873g comparison

On exact `fb317ab005b56e3f6852c0044100df9e63e66daf`, the contributor
identified passing CTS cases that exercised dense reordered loads
in three-target 4x MSAA and fast-linked dynamic rendering at 2x and
4x. The reported epilog loads per sample were 0x10, 0x0 and 0x8, with
stores in descending offset order.

A live four-attachment RGBA16F probe with an unwritten target produced
the expected readback at both 2x and 4x MSAA. Its epilog retained
ascending loads and descending stores.

| Target | Observed pixel |
| --- | --- |
| RT0 | (0.600, 0.100, 0.100, 0.500) |
| RT1 | (0.200, 0.700, 0.200, 0.500) |
| RT2, unwritten | (0.600, 0.600, 0.600, 1.000) |
| RT3 | (0.400, 0.400, 0.900, 0.500) |

The contributor reported zero GPU faults. A separate mixed-format
sparse case with reordered loads was refused cleanly with
`VK_ERROR_FEATURE_NOT_PRESENT`.

[Focused replacement-head report](https://github.com/aurora-silicon/mesa/pull/2428#issuecomment-7616992752)

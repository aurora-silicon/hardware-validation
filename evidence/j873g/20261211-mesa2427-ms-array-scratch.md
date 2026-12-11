# J873g multisample-array scratch results for Mesa #2427

The contributor tested Mesa `b3829a1be85f566f59b2ce1d5abe5fb7a1d44c5a`
against `650374086dc4e4cb7dd712a24278cf6dc82940cf` on a J873g Mac mini
with G18G B1 and kernel `7.3.0-aurora-j873-ave+ #1`. The hardware builds
used the release configuration with assertions disabled. The 782 Vulkan
CTS cases covered the API smoke suite, multisampled image layouts and
2x/4x multisample cases across three pipeline construction paths.

| Build | Pass | Fail | Unsupported |
| --- | ---: | ---: | ---: |
| Baseline | 540 | 48 | 194 |
| Candidate | 588 | 0 | 194 |

All four local unit suites passed. The author reported 48 additional CTS
passes, zero regressions, zero new GPU faults and zero kernel errors.

The assertions-enabled hosted job on the native-tested head aborted in
the new register-pressure fixture. Replacement head
`6a1f3bf4eca9dea329626d17b3907ea1068ef381` changed only the fixture's
coordinate-definition order. The replacement hosted job passed with
485 tests, two skips and zero failures. The maintainer accepted the
release result for the replacement head. The native measurements above
remain attributed to `b3829a1be85f`.

[Author report](https://github.com/aurora-silicon/mesa/pull/2427) ·
[Test-only follow-up](https://github.com/aurora-silicon/mesa/pull/2427#issuecomment-7616097129) ·
[Replacement hosted test](https://github.com/aurora-silicon/mesa/actions/runs/48754689533/job/149879012028)

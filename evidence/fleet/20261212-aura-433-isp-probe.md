# Aura ISP enumeration and resume on J413 and J316s

The [Aura #433 hardware report](https://github.com/aurora-silicon/aura/pull/433#issuecomment-7641444226) covers `7072bc49f910395d3551291970a860e1e17d3508`. Each machine booted the [Stage 2 build](https://github.com/aurora-silicon/aura/actions/runs/48905038716) once with EDGE Linux `3d1b89eef820` and its matching device trees.

| Board | SoC | OS firmware | ISP probe | Video nodes | CPUs online before and after wake |
| --- | --- | --- | --- | ---: | ---: |
| J413 | T8112 | 27.2 | Passed | 10 | 8/8 |
| J316s | T6000 | 13.5 | Passed | 10 | 10/10 |

Both machines woke from ten seconds of s2idle using rtc1. Each passed three GPU smoke tests. J413 used glmark2 and J316s ran gpubench-vk headless. Each machine recorded SELinux enforcing, zero kernel oops, zero DART faults and zero failed units. Saved boot-state checks matched before and after each trial.

These trials cover ISP enumeration. They did not test camera streaming or the new 27.2 path on T6000, T6020 or T8140. The [J700 diagnostic](../j700/20261212-aura-800-433-native-diagnostic.md) used a separate combined build.

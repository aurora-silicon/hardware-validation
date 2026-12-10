# Linux #5553 VP9 decode on J616s

The contributor tested J616s (M4 Pro, T6040) on kernel `7.3.0-m4.269` with libva-v4l2_request-avd 1.3.r11-7. The report identifies test-line commit `2d951718bebb` as a cherry-pick of Linux #5553 at `df83bdb7db8a20bf592d608211267493790aa63a`. The test-line commit was unavailable for independent comparison through GitHub. [Submitted hardware evidence](https://github.com/aurora-silicon/linux/pull/5553)

| VP9 check | Earlier kernel | Candidate kernel |
| --- | --- | --- |
| 1440×2560 sample, NV12 decoded frames compared with libavcodec | 1,034 of 1,046 frames differed | 1,046 of 1,046 frames matched |
| Twenty VP9 encodes across the reported size range | Six sizes produced differing frames | All twenty matched the reference decode |
| AVD DART translation faults | Reported during the affected decodes | Zero on the candidate boot |

The contributor reported 277/277 AVD KUnit cases passing, including the new map-size case, and a passing VP9 host test. The candidate boot had one failed speaker service, also present on earlier boots. The result covers T6040, with other AVD generations and the Fluster suite still outside the report. [Verification and scope](https://github.com/aurora-silicon/linux/pull/5553)

# J516s stacked HDMI, audio lifetime and coherent AVD trial

The five reports below share J516s boot `8c06f3ab`, kernel `7.3.0-s3stack12`, and base `dc9524c6c195`. The integration carried Linux #5548, #5550, #5558, #5563 and #5564. GPU smoke passed with zero reported GPU faults. The 3840×2160 HDMI display stayed lit across three s2idle and three deep cycles, with zero sleep crash lines.

| Change carried in the trial | Reported observation |
| --- | --- |
| #5548 `9ce4574dbdbc` | DCP DP-audio bound and its ALSA controls were readable before and after sleep. Zero reported AV, audio-service or service-lock errors. [Owner row](https://github.com/aurora-silicon/linux/pull/5548#issuecomment-7602062897) |
| #5550 `32b4141589ec` | Three control-FD and two speaker-stream unbind/rebind rounds passed, with zero new kernel errors. [Owner row](https://github.com/aurora-silicon/linux/pull/5550#issuecomment-7602066905) |
| #5558 `f03f42196b09` | The sleep helper was built in. Zero reported SError, fb-helper or fbdev-TTM errors across the six HDMI-lit sleep cycles. This is the measured head in the integration. [Owner row](https://github.com/aurora-silicon/linux/pull/5558#issuecomment-7602070779) |
| #5563 `70ac744c6a5b` | Zero reported DCP or external-DCP crashes, timeout errors, pending-answer warnings or firmware assertions across the six cycles. [Owner row](https://github.com/aurora-silicon/linux/pull/5563#issuecomment-7602073102) |
| #5564 `e3efaf0f6a51` | The baseline s3stack10 and candidate each matched all 1,080 VA-API decoded frames against libavcodec under four 32 MiB cache-dirtying processes. The eight H.264, HEVC, VP9 and AV1 clips span 1080p and 4K. Both boots recorded AVD interrupts for every clip and zero DART faults. The candidate reported the coherent DMA property present. The harness suppressed the benchmark output, so throughput remains unmeasured. [Owner row](https://github.com/aurora-silicon/linux/pull/5564#issuecomment-7602075199) |

The earlier `s3stack11` attempt ended during harness setup before sleep or decode. A separate `s3stack10` #5550 report captured successful teardown and rebind in all five rounds, with 51 controls restored each time. Its generic volume control was absent on this board and the operator withdrew the aggregate failure. [Earlier #5550 scope correction](https://github.com/aurora-silicon/linux/pull/5550#issuecomment-7601909324) · [Shared J700 controls](../j700/20261211-linux5550-5554-stacked-teardown-recovery.md)

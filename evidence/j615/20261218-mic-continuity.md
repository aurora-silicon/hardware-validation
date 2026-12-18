# J615 microphone continuity on 18 December 2026

The saved Fedora 45 installation ran 7.3.0+ (07adaadd88ab), Aura dev-8785b07e4bf4, firmware 27.2 and SGV2 0.82. The processed microphone remains partial.

## Default configuration

A 48 kHz in-memory counter received 893,440 frames. During two muted, zero-input speaker cycles, the kernel granted and withdrew protection twice. Excluding startup, the counter detected the following runs of zero samples lasting at least 480 frames.

| Start frame | Zero frames | Duration (ms) |
| ---: | ---: | ---: |
| 19,456 | 2,700 | 56.25 |
| 359,424 | 2,680 | 55.83 |
| 463,872 | 2,686 | 55.96 |
| 800,768 | 2,655 | 55.31 |

All four gaps aligned with changes from 1024 to 512 frames after accounting for the cumulative frame difference. See [issue 431 and the frame accounting](https://github.com/aurora-silicon/speakerguardd/issues/431#issuecomment-7824354951). The cleanup check exited 1 on a pre-existing pw-dump process. An independent check found the services healthy and no test recorder left running.

## Attempts to verify the proposed fix

Neither initial attempt measured [PR 432](https://github.com/aurora-silicon/speakerguardd/pull/432) at 92b74006. The first used an incorrect session service name after restarting PipeWire. The original configuration hash matched after recovery. The initial mute check covered the protection hold node only. The next preflight found the default output at 0.50 unmuted and refused to proceed before changing the graph. The exact time the volume changed is unknown.

We restored the default output sgv2.voicing.j615 to its original zero volume and muted state. Two readbacks one second apart verified the same default node, zero volume and mute. Neither attempt reached the test audio streams. These checks provide no acoustic result.

## Completed silent comparison with the temporary graph

The [follow-up measurement](https://github.com/aurora-silicon/speakerguardd/pull/432#issuecomment-7825700226) used the configuration from 92b74006e4549f6c10d7fcb6283a8e7e45a3745c on the same boot as the saved baseline. Two muted, zero-input playback cycles produced two grants and two withdrawals.

| Measurement | Saved configuration | Temporary graph |
| --- | ---: | ---: |
| Raw microphone cycles at 512 frames | 23 | 0 |
| Post-start runs of zeros lasting at least 10 ms | 4 | 0 |
| Processed frames received | 893,440 | 912,384 |
| Nominal frames from raw cycles | 895,488 | 912,384 |

All 891 raw microphone cycles in the temporary run used 1,024 frames. The processed stream included 66.75 ms of initial zeros. Matching totals over 19.008 seconds cannot rule out sample loss between independently started streams. The speaker trace repeated cycle 1 and omitted cycle 656. This silent test provides no acoustic result.

The final restoration check exited 1. A separate inspection confirmed the original configuration, zero volume and mute, but found the speaker thread on SCHED_OTHER at priority 0 instead of SCHED_RR at priority 20. The comparison therefore does not establish a complete restoration.

# J413 installed Fedora P210 decode qualification

The lab tested the normal system GStreamer V4L2 decoders on J413 with
saved kernel `5ad369613e0a` and firmware 27.2. A temporary transaction
installed six signed GStreamer RPMs, including the matching GTK and Qt6
companion packages required by the installed plugins.

| Fixture | Matching decoded frames |
| --- | ---: |
| H.264 10-bit 4:2:2 at 720p | 12/12 |
| H.264 10-bit 4:2:2 at 4K | 12/12 |
| HEVC 10-bit 4:2:2 at 720p | 12/12 |
| HEVC 10-bit 4:2:2 at 4K | 12/12 |

All four frame hash lists matched the prior J413 control and the archived
installed results on J473 and J615. The operator recorded zero scoped AVD
faults, restored the six original signed packages and confirmed that the
saved health snapshots were byte-identical before releasing J413.

[Fedora P210 package changes](https://github.com/aurora-silicon/fedora-aurora/pull/573) ·
[Saved kernel workflow](https://github.com/aurora-silicon/linux/actions/runs/48702933790)

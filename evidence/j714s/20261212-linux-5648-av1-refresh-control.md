# Linux #5648 AV1 refresh control on J714s

J714s (M5 Pro, T6050) ran Boot #18, kernel `7.3.0-j714s-b18+`. The comparison stack used Linux `6e5bab1b5b08` plus 22 PR heads and included `2008db05bc54358f2bbb04511c40738c85b32eda` unchanged. The AVD node exposed `av1_refresh_frame_flags_unused` as a read-only control with value 1. The operator reported successful AV1 decode and zero failed services on the stacked boot. [Native receipt](https://github.com/aurora-silicon/linux/pull/5648#issuecomment-7630537989)

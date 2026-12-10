# J773g AOP probe and resume for Linux #5569

The operator ran J773g (M4 Mac mini) on `7.3.0-j773g-main6s`, boot `87f6180c`. The stacked kit carried Linux #5569 at `3ab56b83` with Linux #3385, #5189 and #5568 on `dc9524c6`. The operator verified that all 12 PR files are byte-identical at the later reviewed head `42fb8640c9b9ded3ebf375af41b1174bfd14b3e6`.

The AOP service and voice-trigger device were present both at boot and after s2idle. The operator reported zero AOP reply, timeout or refusal errors, and both audio cards remained present. This run checked service and device availability across suspend.

[J773g operator report](https://github.com/aurora-silicon/linux/pull/5569#issuecomment-7603488680)

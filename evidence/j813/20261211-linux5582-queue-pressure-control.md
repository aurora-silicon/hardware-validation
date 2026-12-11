# J813 Linux #5582 queue-pressure control

The operator tested exact Linux #5582 head `1ea827c34fee3d650f050e8d9a0a7742ae8d83f1` on J813 with firmware 27.2, kernel `7.3.0-aurora-j813-5582+` and boot `63859a08-a993-460f-8ef5-40960159a847`. There were zero failed units and 113/113 Asahi KUnit suites passed. The supported Vulkan CTS cases passed, including all six reported groups.

The queue-pressure comparison exercised refusal before graph installation. The operator observed zero GPU faults, timeouts or retained firmware-linked objects and an immediate 8/8 Vulkan smoke pass. Post-install failure cleanup remains outside this run.

[Exact-head operator report](https://github.com/aurora-silicon/linux/pull/5582#issuecomment-7605848738)

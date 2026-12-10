# J773g memory-accounting regression check for Linux #3704

The operator tested J773g on exact Linux head `35da16ea3c67137e5d56e1db7f4d284d40092767`, kernel `7.3.0-j773g-main5s`, boot `aa0de1e9-36df-4f41-be86-b4aa87593816`, with the system Asahi ICD. This is a G16G shared memory-accounting control.

The compute list returned 12,040 passes and 55,513 unsupported from 67,553 cases, with zero failures. Five concurrent VM workloads had zero failures and no recorded GPU recovery or device loss. The 128 MiB memory-cap check returned the expected GEM allocation refusal and the unconfined retry passed 1/1.

[J773g operator report](https://github.com/aurora-silicon/linux/pull/3704#issuecomment-7601324367)

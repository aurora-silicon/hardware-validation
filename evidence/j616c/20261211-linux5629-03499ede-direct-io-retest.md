# J616c exact Linux #5629 direct-polling follow-up

The contributor tested exact head `03499edeb48611e5eef6d713bbe12bde5974d156` on J616c (M4 Max), running `7.3.0-lab03499ede-b5d7`. Boot health passed. A 64 MiB direct I/O integrity check was bit-exact by SHA-256. The contributor observed zero storage, Btrfs, device-mapper or lockdep warnings. [Exact contributor retest](https://github.com/aurora-silicon/linux/pull/5629#issuecomment-7618912897)

Reported fio sequential read was 2,495.6 MB/s, up 11.2% against the recorded control. Sequential write was 3,516.1 MB/s with completion latency of 185.8 µs. Random 4 KiB read was 302.37 kIOPS. Random 4 KiB write measured 109.86 and 88.78 kIOPS in separate passes. [Control and workload details](https://github.com/aurora-silicon/linux/pull/5629)

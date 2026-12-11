# J616c exact Linux #5631 Btrfs direct I/O retest

The contributor ran `4bb531b357bdd1fc3c4a49b6a1c9beb6cf68702e` on J616c (M4 Max) with kernel `7.3.0-lab4bb531b3-5222`. Boot health passed. A 64 MiB direct I/O write/read integrity check matched bit for bit. The loopback partial direct write of 768 KiB and the 240 KiB inline-tail split read passed. The deliberate one-byte checksum corruption returned `-EIO`. The contributor observed zero storage, Btrfs or lockdep warnings. [Exact contributor retest](https://github.com/aurora-silicon/linux/pull/5631#issuecomment-7618737877)

The reported fio sequential read was 2,648.8 MB/s, up 18.0%, and sequential write was 4,198.4 MB/s, up 30.2% against the stated `none` scheduler control. Write completion latency was 175.2 µs. Random 4 KiB read was 302.58 kIOPS. Random 4 KiB write measured 114.18 and 86.52 kIOPS in separate passes. [Original control configuration](https://github.com/aurora-silicon/linux/pull/5631)

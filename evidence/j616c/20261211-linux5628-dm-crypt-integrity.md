# J616c dm-crypt integrity and throughput for Linux #5628

The author tested `63b020004c9f52ddd2af8256565e68bfd430d6f4` on a
J616c M4 Max with an Apple SSD, LUKS2 AES-256-XTS and Btrfs. A 64 MiB
direct-write sample matched its direct and buffered readbacks by SHA-256.
All ten observed crypto workers ran on P-cores. The author recorded zero
failed units and zero storage, crypto, Btrfs or lockdep warnings.

| Workload | Stock with `none` | Candidate with `none` |
| --- | ---: | ---: |
| Sequential read | 2,244.0 MB/s | 2,467.0 MB/s |
| Sequential write | 3,224.4 MB/s | 3,459.5 MB/s |
| Random 4 KiB read | 294.32 kIOPS | 291.99 kIOPS |
| Random 4 KiB write | 109.69 kIOPS | 104.14 kIOPS |

[Contributor's exact-head hardware report](https://github.com/aurora-silicon/linux/pull/5628)

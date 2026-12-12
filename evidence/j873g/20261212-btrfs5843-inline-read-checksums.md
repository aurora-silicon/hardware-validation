# J873g Btrfs direct-read checksum verification

The [contributor's hardware report for Linux #5843](https://github.com/aurora-silicon/linux/pull/5843) covers a Mac mini M6 (T8152, 16 KiB pages) at [7179733ad90cc50364638cd097007ed965cff126](https://github.com/aurora-silicon/linux/commit/7179733ad90cc50364638cd097007ed965cff126). The regression is tracked in [Linux #5755](https://github.com/aurora-silicon/linux/issues/5755).

The contributor used synchronous direct reads on a disposable CRC32C Btrfs filesystem over a two-queue network block device. The filesystem used 16 KiB sectors and nodes.

| Read | Baseline b4d11e798fe6, corrupted data | PR head, valid data | PR head, corrupted data |
| --- | --- | --- | --- |
| 64 KiB, single bio | Returned the changed byte without a warning | Exact match | EIO and checksum warning at offset 49152 |
| 512 KiB, split bio | Returned the changed byte without a warning | Exact match | EIO and checksum warning at offset 262144 |

All 92 reported in-kernel sanity test stages passed, including the new saved-iterator checks at 16 KiB and 4 KiB sector sizes. The contributor reported restoring the saved default kernel.

This evidence covers CRC32C on the tested NBD path. Other checksum algorithms and physical storage backends were outside the test. The report does not identify the Aura or stub version. General storage status is unchanged.

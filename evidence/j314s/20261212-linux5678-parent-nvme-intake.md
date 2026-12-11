# J314s storage and timer results before Linux #5678

The author reported a Linux 7.3 intake replay of the #5629 parent on a J314s M1 Pro. The Apple NVMe KUnit case armed its timer and retired the IRQ request, then the end-I/O bitmap assertion failed. The test expected bit 4 and observed zero. [Author report](https://github.com/aurora-silicon/linux/pull/5678) · [Timer job](https://lab.omarchy-mac.org/jobs/j1212-012454-91a0)

The parent storage qualification passed six OpenSSL vectors and direct and buffered verification of an 8 GiB file. [Storage job](https://lab.omarchy-mac.org/jobs/j1212-011524-5b81)

The draft identifies `69c64b155f19` as the parent and `4a80ce46ceff3f276a4d17188bfdf2e3cef844b2` as its proposed test-fixture follow-up. The reported outcomes are from the parent intake. Validation of the follow-up was still in progress.

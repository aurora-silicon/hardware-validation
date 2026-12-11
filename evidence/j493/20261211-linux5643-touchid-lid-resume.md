# J493 fingerprint unlock after lid wake on Linux #5643

The author tested exact head `4cdf08b1fa673af8bdd4d140629c40bd67d9e932` on a J493 M2 MacBook Pro (T8112). The kernel offered s2idle. After both of two lid sleep and wake cycles, fprintd retained the internal reader and GNOME unlocked with a fingerprint. The author reported zero failed units and no `/dev/sep-bio` open error. [Author hardware report](https://github.com/aurora-silicon/linux/pull/5643#issuecomment-7623162181)

The same Mac also unlocked after one lid wake with baseline `7.3.0.aurora1-57` (main `84734bd09c`). That kernel predates the original sensor lease change. This row covers post-wake fingerprint unlock. Enrolment and sudo authentication were outside the reported test.

# J316s SEP biometric device opens after suspend-to-idle and deep sleep

Linux `c0f2c875bcdd2c7370bca46c54f8e4837f7e1b94`, which includes #5643, reported Touch ID ready. Across three suspend-to-idle wakes, the post-wake windows recorded 7,893 successful `/dev/sep-bio` opens with zero `EBUSY` responses or other open errors. The saved-kernel control at `8b06c2bae9f9` returned two, two and five `EBUSY` responses after the three wakes. [Exact Edge build](https://github.com/aurora-silicon/linux/actions/runs/48801503723) · [Public trial report](https://github.com/aurora-silicon/linux/issues/5640#issuecomment-7629543296)

The first two deep wakes recorded 5,216 successful opens with zero `EBUSY` responses or other open errors. The SSH session timed out during the third deep cycle, leaving that cycle unverified. The operator verified restoration to the saved kernel after the one-shot trial. The trial measured device availability without a fingerprint scan.

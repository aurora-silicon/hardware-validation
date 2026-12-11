# J700 SEP biometric device opens after deep sleep

Linux `c0f2c875bcdd2c7370bca46c54f8e4837f7e1b94`, which includes #5643, resumed through three RTC-triggered deep-sleep cycles. The post-wake windows recorded 8,229 successful `/dev/sep-bio` opens with zero `EBUSY` responses or other open errors. The Touch ID diagnostic reported ready with the sensor online. [Exact Edge build](https://github.com/aurora-silicon/linux/actions/runs/48801503723) · [Public trial report](https://github.com/aurora-silicon/linux/issues/5640#issuecomment-7629543296)

The saved-kernel control at `864126f1e305` also recorded zero `EBUSY` responses across three deep wakes. The operator verified restoration to the saved kernel after the one-shot trial. The trial measured device availability without a fingerprint scan.

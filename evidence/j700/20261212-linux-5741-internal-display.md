# J700 internal display on firmware 27.2

The [Linux #5741 hardware report](https://github.com/aurora-silicon/linux/pull/5741#issuecomment-7643512629) covers MacBook Neo J700 (T8140), kernel `7.3.0+` at `4663473497c28a85c739a2e38cb67ec22a8cf3fc`, from [build 48916635493](https://github.com/aurora-silicon/cloud-build/actions/runs/48916635493). Both OS and system firmware reported 27.2. This diagnostic boot used Stage 2 `b93a92cf49ae` and a temporary device tree with AVE omitted. Default-install ratings remain separate.

The internal display controller bound and retired boot scanout on the sixth displayed swap. The connected and enabled eDP panel ran at 2408×1506 and the backlight read 525/525. No display controller crash or indicator refusal was reported. The external controller refused the unsupported handoff. The memory controller bound.

## Suspend results corrected from the boot journal

Both s2idle cycles succeeded. The sole deep sleep attempt failed. The kernel recorded the DCP running unbound and the sleep controller explicitly refused entry because a required coprocessor was still running. The same boot’s suspend counters reported `success=2`, `fail=1` and `last_failed_errno=-16` (EBUSY). These counters and the journal supersede the initial report of successful deep sleep.

The PMU clock identified as apple-pmu-rtc mapped to rtc0 on this boot. The panel and 525/525 backlight recovered after the refusal, and zero system services failed. The suspend entry and exit messages mark the attempt and its return.

## Other observations

The ISP bound and exposed video0. This was a passive camera check only. Streaming was deferred because available space was below the test floor.

GPU startup on this display kernel stopped at preparation with EIO. The [separate GPU trial](20261212-linux-5742-gpu-startup.md) used a different kernel.

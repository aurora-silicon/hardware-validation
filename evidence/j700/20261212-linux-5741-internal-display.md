# J700 internal display on firmware 27.2

The [Linux #5741 hardware report](https://github.com/aurora-silicon/linux/pull/5741#issuecomment-7643512629) covers MacBook Neo J700 (T8140), kernel `7.3.0+` at `4663473497c28a85c739a2e38cb67ec22a8cf3fc`, from [build 48916635493](https://github.com/aurora-silicon/cloud-build/actions/runs/48916635493). Both OS and system firmware reported 27.2. This diagnostic boot used Stage 2 `b93a92cf49ae` and a temporary device tree with AVE omitted. Default-install ratings remain separate.

The internal display controller bound and retired boot scanout on the sixth displayed swap. The connected and enabled eDP panel ran at 2408×1506 and the backlight read 525/525. No display controller crash or indicator refusal was reported. The external controller refused the unsupported handoff. The memory controller bound.

The operator reported two successful s2idle cycles and one successful deep sleep cycle. The PMU clock identified as apple-pmu-rtc mapped to rtc0 on this boot. The panel and 525/525 backlight returned after deep sleep with zero failed services. The ISP bound and exposed video0. This was a passive camera check only. Streaming was deferred because available space was below the test floor.

GPU startup on this display kernel stopped at preparation with EIO. The [separate GPU trial](20261212-linux-5742-gpu-startup.md) used a different kernel.

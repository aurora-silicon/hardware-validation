# J773g Stage 2 watchdog baseline for Aura #791

Two sessions on J773g M4 used the same Stage 2 build `1.0.0b18-g0745e`. Both logged that the boot watchdog was off after host attachment. One remained in the proxy for six minutes. The other reset approximately 178 seconds after the watchdog was armed.

This baseline describes the intermittent reset on b18. A timed host-attached hold on candidate `272f8d11699ec9332bfffa28ff95ed8c2eb216aa` remains open. The separate J713 result covers ordinary candidate boot and disarm readback.

[J773g baseline report](https://github.com/aurora-silicon/aura/issues/791) · [Candidate peer status](https://github.com/aurora-silicon/aura/pull/792#issuecomment-7613832066) · [J713 normal boot](../j713/20261211-aura792-stage2-normal-boot.md)

# Linux #3843 J714s GPU load control

The contributor included Linux #3843's earlier `d7e42793a61d` in J714s batched kernel `7.3.0-j714s-b11+`, local head `e7ab6d7b65c2`. The machine booted with zero failed units and no new warnings compared with the preceding boot. The report records three Vulkan gpubench records, 17 stress tests and four A/B records, with zero G17 watchdog, quarantine, hang or recovery lines. [Contributor row](https://github.com/aurora-silicon/linux/pull/3843)

The load run exercised normal scheduling. A quarantine event and a native run on `883e044317025b27b4d53ea9f72486806dc78d69` remain pending.

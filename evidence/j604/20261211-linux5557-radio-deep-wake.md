# J604 radio retention across power-loss wakes

The contributor tested J604 M4 with Linux `bdbadaf28ce4699aadabf7d482aa2f371005fd91` on battery, with no peripherals attached and default ASPM settings. The radio remained available after all 14 deep-sleep power-loss wakes. The same machine had previously lost the radio after roughly one in three wakes, as reported by the contributor.

The port 2 link dropped on the sixth wake. During the remaining eight wakes its DART remained gated and the contributor observed zero SErrors. The SD reader stayed unavailable after the link loss. Port 2 link retention and coverage on other Macs remain open.

[Exact J604 hardware report](https://github.com/aurora-silicon/linux/pull/5557) · [Related link-loss issue](https://github.com/aurora-silicon/linux/pull/5338)

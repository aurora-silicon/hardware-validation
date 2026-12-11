# J813 SoC die trips for Linux #5630

The contributor tested the J813 DTB from
`ea85ebab3b785d42096c27b1a71699bd962c8464` in a guarded one-shot with the
saved kernel. The existing SoC die zone found all 26 listed sensors and
reported two trips, passive at 100 °C and hot at 110 °C. The contributor
cited the J813 ADT as the source for both values.

The reported zone readings were 29.093 °C at idle, 99.562 °C under brief
CPU load, and 65.718 °C while cooling. The load sample stayed below the
passive trip. The contributor reported a clean return to the saved boot.

[Exact DTB and ADT evidence](https://github.com/aurora-silicon/linux/pull/5630)

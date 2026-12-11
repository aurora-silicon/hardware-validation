# J873g SoC die zone and thermal pressure for Linux #5627

The contributor tested J873g with the DTB from
`4bcfb9880f1cef408210d13ec54b14fc61ea096f` in a guarded one-shot using
the saved kernel. The driver registered `macsmc_soc_die`, found all 30
listed sensors, and kept all 30 existing per-sensor zones. The new zone
reported passive and hot trips at 100 °C and 110 °C. The thermal pressure
attribute was present and reported level zero.

The author reported 33.156 °C at idle, 37.203 °C during a brief CPU load
and 34.015 °C after cooling. That sample stayed below the passive trip.
The pressure level remained zero and the kernel log contained zero
`macsmc` or thermal errors. The contributor reported a clean return to
the saved boot.

[Contributor's DTB test](https://github.com/aurora-silicon/linux/pull/5627) ·
[J873g ADT trip source](https://github.com/aurora-silicon/linux/pull/5627#issuecomment-7614928932)

# J873g fragment depth clamp in Mesa #2447

The author tested Mesa `c9c7607e324cfb272077277bc26cc6401f1b830f` on J873g (T8152, G18G B1) with kernel `7.3.0-aurora-j873-ave+`. The Mesa Asahi suite recorded 290 passes, one skip and zero failures, including the new fragment depth clamp fixture. The author reported zero GPU faults. [Author hardware report](https://github.com/aurora-silicon/mesa/pull/2447)

| Candidate CTS group | Reported passes | Reported failures |
| --- | ---: | ---: |
| Fragment side effects | 18 / 20 | 0 |
| Fragment operations | 116 / 151 | 0 |
| Clipping | 308 / 308 | 0 |

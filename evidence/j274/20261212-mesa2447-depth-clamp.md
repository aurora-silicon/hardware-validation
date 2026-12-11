# J274 fragment depth clamp in Mesa #2447

The author tested Mesa `c9c7607e324cfb272077277bc26cc6401f1b830f` on J274 (T8103, G13G) with kernel `7.3.0-j274-sleep+`. The fragment side-effects CTS group rose from 16 of 20 passes at `09ae90972920` to 18 of 20 at the candidate. The two newly passing cases exercise depth-NEVER with color side effects before and after the depth operation. The author reported zero regressions or GPU faults. [Author hardware report](https://github.com/aurora-silicon/mesa/pull/2447)

| Candidate CTS group | Reported passes | Reported failures |
| --- | ---: | ---: |
| Rasterization | 5,713 / 15,019 | 0 |
| Fragment operations | 116 / 151 | 0 |
| Clipping | 308 / 308 | 0 |

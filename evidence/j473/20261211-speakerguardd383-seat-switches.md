# Speakerguardd #383 seat changes on J473

J473 (Mac mini M2) ran a logged-in desktop on seat0. The operator switched between tty2 and tty5 eight times in eight seconds, comparing the existing service with a temporary `StartLimitIntervalSec=0` override matching Speakerguardd #383 at `4b25a7fa14442cdfb46e196423dcbc8ef4aef73f`. The comparison used the older package's `speakerguardd-v2-seat.*` units. [J473 hardware report](https://github.com/aurora-silicon/speakerguardd/pull/383#issuecomment-7596834678)

| Check | Baseline | With the override |
| --- | --- | --- |
| Service starts in the burst | 5, then `start-limit-hit` | 16, all successful |
| Path unit after the burst | Failed with `unit-start-limit-hit` | Active |
| One further switch | Zero service starts | Two service starts |

Other Speakerguardd units were in the same state before and after the comparison. The operator removed the override afterwards. This trial verifies the unit setting on the older installed package. The report leaves installation and operation of the exact-head package outside its coverage.

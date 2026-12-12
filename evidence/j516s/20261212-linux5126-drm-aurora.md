# J516s GPU trials for [Linux #5126](https://github.com/aurora-silicon/linux/pull/5126)

Contributor reports through 12 December 2026. Each link identifies the trial or kit. These earlier results leave [df822600711f](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7642614507) unverified. Default-install status is unchanged.

| Driver revision | Reported result |
| --- | --- |
| [`e351e13`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7551071550) | CTS subset and handover passed. Four forced recoveries completed. |
| [`f786342b`](https://github.com/aurora-silicon/linux/pull/5126) | Kit passed with zero CTS failures. |
| [`8d55e5d9`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7574504830) | QUICK passed, including 3/3 kill-then-job. |
| [`f7c03486`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7574889185) | QUICK passed on the M3 trial kernel. |
| [`5df560e82d9a`](https://github.com/aurora-silicon/linux/pull/5126) | QUICK passed. During a separate hang test the watchdog fired after 5 s and four workers exited within 6 s. |
| [`a8cd34e26eb5`](https://github.com/aurora-silicon/linux/pull/5126) | QUICK and latency probe passed. First render submitted in 0.242 ms. |
| [`3491e29de6f8`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7598610629) | FULL, memory and all six defer checks passed. |
| [`25bd7ee774d4`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7599986917) | CTS had zero failures and defer passed 6/6. Idle memory exceeded tolerance by 6 kB. |
| [`502fc47959a7`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7611238230) | QUICK and FULL passed with a lab module and adjusted Kconfig dependency. First render exceeded 1 ms on a P core (5.703 and 1.068 ms). Unpinned and E-core trials passed. |
| [`6171defffced`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7634923927) | Partial KICK prefix ordering passed in aurora_kick_outputs on 7.3.0-m3f6171. KTAP had zero failures. The runner exited 1 because an unrelated cache log line was absent. |

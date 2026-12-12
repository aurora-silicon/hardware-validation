# J773g GPU trials for [Linux #5126](https://github.com/aurora-silicon/linux/pull/5126)

Contributor reports through 12 December 2026. Each link identifies the trial or kit. These earlier results leave [df822600711f](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7642614507) unverified. Default-install status is unchanged.

| Driver revision | Reported result |
| --- | --- |
| [`e351e13`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7551071550) | CTS subset and handover passed with zero firmware events during client churn. |
| [`f7c03486`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7576196520) | QUICK passed. |
| [`5df560e82d9a`](https://github.com/aurora-silicon/linux/pull/5126) | QUICK passed. The separate hang test triggered the watchdog at 5 s. All four workers exited within 23 s. |
| [`a8cd34e26eb5`](https://github.com/aurora-silicon/linux/pull/5126) | QUICK and latency probe passed. First render submitted in 0.147 ms. |
| [`3491e29de6f8`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7600011562) | FULL, defer and GPUBench passed. |
| [`25bd7ee774d4`](https://github.com/aurora-silicon/linux/pull/5126#issuecomment-7600457706) | FULL and defer passed. Seven CTS groups had zero failures. GPUBench passed 23/23. |

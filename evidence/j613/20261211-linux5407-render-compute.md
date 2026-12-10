# Linux #5407 render and compute scheduling on J613

On J613 (M3, aurora-g16), bidirectional render and compute serialization in trial `a003b26f` passed 11/11 rows across two boots without GPU faults or recovery. Maximum render-completion wait reached 7,094 ms. The installed short-workload control passed with a 26 ms maximum wait. The two longest trial rows reported maximum wait only because per-completion logs were incomplete.

The one-direction wait in `b693d623` lost the device in all five long-workload rows. The short row also lost the device in the ray-query lane, a single observation with no matching GPU fault line. The report records ten GPU faults across that trial and passing compute, render and copy smoke afterwards. The owner reports disarming the trial and returning to the default boot.

[Two-direction trial and latency](https://github.com/aurora-silicon/linux/issues/5407#issuecomment-7596034445) · [One-direction trial](https://github.com/aurora-silicon/linux/issues/5407#issuecomment-7598715017)

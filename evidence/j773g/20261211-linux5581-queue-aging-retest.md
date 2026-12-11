# J773g Linux #5581 queue-aging retest

On J773g, the operator ran the queue-priority workload on Linux #5581 head `f9363e8221911bdaf79b352049321cbfda801f9f` using `7.3.0-j773g-g5581`. Neither mixed-priority candidate run starved. The older main4 baseline also completed without starvation on this boot, though it had starved in an earlier run.

The matched-base first-run comparison reported 27,973 completions on main `8b06c2bae9f9` and 28,324 with #5581. The older baseline recorded 48,526 on its first run and about 12,600 in runs two and three. Main `8b06c2bae9f9` also dropped to about 12,600 on repeat. The comparison leaves the earlier main regression and run-to-run state effect with their existing investigations.

[Candidate retest](https://github.com/aurora-silicon/linux/pull/5581#issuecomment-7606758415) · [Matched-base throughput](https://github.com/aurora-silicon/linux/pull/5581#issuecomment-7607036228)

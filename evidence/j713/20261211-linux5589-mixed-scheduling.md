# J713 mixed GPU scheduling test for Linux #5589

The contributor tested exact Linux head `1ee6bb7e0b7853ba195ea3eb27f705441337a9c0` on J713 (M4 MacBook Air) in one boot with Borealis.

With render work running alongside 400 ms compute dispatches, the candidate completed 12 of 12 runs without losing the device. The default build lost the device in two of five runs.

For three 20-second runs alongside 25 ms compute dispatches, the default build completed 22,863, 23,730 and 19,526 renders. The candidate completed 9,342, 19,656 and 24,091. The contributor left the cause of the slower first candidate run open. The M3 comparison on the new timing is still due.

[J713 contributor report](https://github.com/aurora-silicon/linux/pull/5589)

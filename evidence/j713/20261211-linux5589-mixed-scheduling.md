# J713 mixed GPU scheduling test for Linux #5589

The contributor tested exact Linux head `1ee6bb7e0b7853ba195ea3eb27f705441337a9c0` on J713 (M4 MacBook Air) in one boot with Borealis.

With render work running alongside 400 ms compute dispatches, the candidate completed 12 of 12 runs without losing the device. The default build lost the device in two of five runs.

For three 20-second runs alongside 25 ms compute dispatches, the default build completed 22,863, 23,730 and 19,526 renders. The candidate completed 9,342, 19,656 and 24,091. The contributor left the cause of the slower first candidate run open. The M3 comparison on the new timing is still due.

In a later J713 control, the GPU was lost once on that same candidate with older Mesa and once on the saved kernel. The owner reported no loss with current Mesa. The control used `1ee6bb7e0b78` and prompted the separate follow-up recorded in the [#5583 receipt](20261211-linux5583-mixed-scheduling.md).

The contributor then tested the merged PR head `2558ca35e20c8639bcffbe159ac05ec63e6bd9ab` on J713. Mixed rendering and 400 ms compute completed 12/12 runs with zero GPU faults or device loss. In the 25 ms compute comparison the three trial runs completed 16,957, 24,009 and 19,580 renders. The first trial run remained slower than the first saved run. Linux #5589 landed at `1e5385b3775d`.

The installed Mesa passed the separate query-ordering case 5/5 on J713 with Mesa #2234 present. The owner then closed #5583.

[J713 contributor report](https://github.com/aurora-silicon/linux/pull/5589) · [Older-Mesa follow-up](https://github.com/aurora-silicon/linux/pull/5589#issuecomment-7608985457)

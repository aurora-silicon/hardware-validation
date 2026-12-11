# J615 Linux #5589 mixed GPU scheduling

J615 tested exact Linux `2558ca35e20c8639bcffbe159ac05ec63e6bd9ab` on one Borealis boot. The contributor reported zero device losses and zero GPU faults. With the 400 ms compute test, the longest render wait was 0.86 seconds on both arms. In a separate 60-second mixed run, it fell from 1.9 to 1.7 seconds. The two 25 ms trial runs completed 4,801 and 6,029 renders, compared with 5,797 and 6,267 on the #5575 base.

[Exact J615 and J713 report](https://github.com/aurora-silicon/linux/pull/5589)

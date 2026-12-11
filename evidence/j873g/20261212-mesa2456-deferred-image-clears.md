# J873g Mesa #2456 deferred image clears

The author tested Mesa `d81a40532def862f2d2e2b8eee163a159f348d1c` on J873g (G18G B1) with kernel release `7.3.0-aurora-j873-ave+`. The five CTS groups together recorded 14,053 passes, zero failures and zero GPU faults. The author also verified pixel and depth readback and a standalone clear followed by a copy to a buffer.

In a 1920×1080 clear-plus-draw comparison with 200 iterations and three alternating runs, the whole-image clear path improved from 284.68 to 90.91 ms median. The empty clear-pass path improved from 278.40 to 91.55 ms median. [Author measurements](https://github.com/aurora-silicon/mesa/pull/2456)

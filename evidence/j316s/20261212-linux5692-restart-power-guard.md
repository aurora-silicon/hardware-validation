# J316s restart after deep sleep with the revised Linux #5692 power guard

The lab booted Linux `7476c15f93eb939ca650c3bd7c7b6a87938a6b5b` with kernel release `7.3.0-aurora-rh5639b` as a one-shot on J316s (T6000). After two deep sleeps, a plain reboot took 25.8 seconds from the last journal line to the next kernel. The author reports that the revised power guard detected both stopped external display coprocessors and that zero units failed. The earlier J413 comparison used the preceding kernel revision. [Lab result](https://github.com/aurora-silicon/linux/pull/5692)

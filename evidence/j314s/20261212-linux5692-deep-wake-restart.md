# J314s restart after deep wake on Linux #5692

The reporter tested the landed Linux revision `d363739b4d56e32333d4d1d69cc58157c6c082e6` on J314s (T6000). Following one suspend-to-idle cycle and one deep cycle, the journal-to-next-kernel gap was 19.0 s, with 16.9 s of firmware and loader time. This gives a 2.1 s estimate to reset. The fresh-boot control gave a 26.9 s gap, 20.8 s firmware and loader time, and a 6.1 s estimate to reset. Both restarts completed unaided. [Exact landed retest](https://github.com/aurora-silicon/linux/issues/5639#issuecomment-7631706684)

The earlier kernel `c81f3f227cbe` took 18.5 s to reset after the same sleep pattern, versus 5.9 s in the fresh-boot control. The single-run comparison shows the earlier added delay was absent in the retest. [Earlier timing report](https://github.com/aurora-silicon/linux/issues/5639#issuecomment-7619061059)

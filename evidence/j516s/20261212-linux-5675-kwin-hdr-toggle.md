# Linux #5675 KWin HDR toggle on J516s

The maintainer tested the patch for Linux `cc7cc45effeda4d7275a6a17a7f232e06cc72a13` on J516s (M3 Pro, T6030, firmware 27.2). The trial kernel `7.3.0-m3stk5631` used main `4e088b3ef7f6`, a patch-ID-equivalent copy of #5675 and #5631.

KWin enabled and disabled HDR on the internal XDR panel. The internal panel and HDMI output retained their modes, and the maintainer reported zero new display-driver errors, timeouts or crashes and verified the stock return. The panel had no inherited curve to clear, so this run covers the HDR toggle. [Maintainer validation](https://github.com/aurora-silicon/linux/pull/5675#issuecomment-7635604650)

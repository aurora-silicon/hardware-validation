# J700 deep-sleep display-controller verification for Linux #5563

The contributor tested kernel `7.3.0-neo-stk1+` on J700 (G17P B1), boot `190ee37b-4c5d-43fb-9806-7e2dd0c41eff`, with Linux #5563 and other changes stacked on `b60eced5cbdf`. The kernel used #5563 head `52a4c9a40e94`. The contributor compared current head `70ac744c6a5b9e675f1f0ca94197fb81a73e4ab0` and reported a line-wrapping change in the runtime code with no token change, plus changes to host tests.

All four deep-sleep cycles resumed with the external display disconnected. The external display controller returned to running and the internal panel reconnected each time. The contributor reported zero controller crashes, display-connect timeouts and kernel errors across the four cycles. The run covers a disconnected external display.

[J700 contributor report](https://github.com/aurora-silicon/linux/pull/5563#issuecomment-7602389341)

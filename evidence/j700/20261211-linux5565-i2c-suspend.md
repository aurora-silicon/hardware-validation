# J700 I2C suspend verification for Linux #5565

The contributor booted J700 (G17P B1) with Linux `7.3.0-neo-stk1+`, boot `190ee37b-4c5d-43fb-9806-7e2dd0c41eff`. The stacked kit carried exact Linux #5565 `cce3d78aa079858c4c778b4c3073d58314b2c66e` on main `b60eced5cbdf` alongside Linux #5554, #5547, #5558, #5550 and #5563.

Both reset properties were present in the live device tree. Both I2C adapters and their devices remained operational across all four deep-sleep cycles. The codec resumed and all 25 audio controls remained readable. The USB hub and repeater resumed, and the operator observed no bus-stuck events. The run covers normal suspend and resume on this stacked boot.

[J700 contributor report](https://github.com/aurora-silicon/linux/pull/5565#issuecomment-7602390652)

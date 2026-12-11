# J615 USB enumeration on Edge 5a625fe1

The owner tested signed Edge `5a625fe10bccfe3430661d2784ec887fe8529c65` with Aura `e71356c8` on J615. USB root counts were four on the saved kernel before and after wake, zero on initial candidate boot and two after candidate wake. Two persisted through the 418-second sample. Panel, GPU, Mesa, Wi-Fi, wake and active speaker protection passed.

The owner rejected promotion and verified the saved Edge `876e1144deec` and Stage 2 `7f9ed091` return. The saved kernel registered two roots at 403.8 seconds and still had two at 445 seconds, on a different xHCI controller from the candidate pair. Kernel causality is open.

Lab evidence is retained in `traces/boot/20261211-edge-promote/j615-p1404-5a625fe1`.

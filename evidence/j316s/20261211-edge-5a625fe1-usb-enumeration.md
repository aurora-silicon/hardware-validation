# J316s USB enumeration on Edge 5a625fe1

The owner tested signed Edge `5a625fe10bccfe3430661d2784ec887fe8529c65` with Aura `e71356c8` and the verified J316s DTB. The saved baseline had two USB roots. The candidate had zero at 240 seconds and again at 308 seconds after a successful wake. Vulkan smoke passed 3/3 and the Mesa checks passed 2/2. The observed window ends before the separate 403-second late-registration control.

The owner rejected promotion and verified return to saved Edge `a83e69cc592b` and Stage 2 `0a36942a`, with a successful GRUB boot, empty next entry, Enforcing SELinux and zero failed units. The saved return also had zero USB roots through the 408-second timer sample and the owner's 421-second check. On the prior saved boot the root pair registered at roughly 3,540 seconds and re-registered later. Both candidate and saved observations show delayed or absent registration. These samples leave kernel causality and the matched physical fixture comparison open.

Lab evidence is retained in `traces/boot/20261211-edge-promote/m1pro-p1301-5a625fe1`.

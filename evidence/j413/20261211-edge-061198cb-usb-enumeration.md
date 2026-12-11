# J413 USB enumeration and saved-return control

The owner tested signed Edge `061198cb556b7cd2b38bdc1446faddb6ff9fe4b4` with Aura `e71356c8` and the authenticated board DTB. The saved baseline had two USB roots. The candidate had zero at 416 seconds and after wake. The owner rejected promotion to the saved default.

The return to saved Edge `876e1144` and Aura `63b989e2` verified GRUB success, empty next entry, Enforcing SELinux and zero failed units. That saved boot also had zero USB roots at 417 seconds. The comparison records persistent enumeration failure on both sampled boots and leaves the cause and the physical SSD fixture comparison open.

At 943 seconds on the same saved return, both SoC USB controllers were bound to dwc3-apple, all three Type-C ports reported device role and no xHCI platform device or USB root bus was present. The follow-up with the known-good downstream fixture remains open.

Lab evidence is retained in `traces/boot/20261211-edge-promote/j413-p1229-061198cb` and `work/swarm/scratch/edge-promote-20261211/j413-saved-controller-state-1256.txt`.

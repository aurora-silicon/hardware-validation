# J413 USB enumeration follow-up on Edge 8a8ef56f

After the six-board qualification, a separate guarded J413 trial tested Edge `8a8ef56f2065c46a3a8830c7f3c70664af0ddd4b`. The USB root-hub counts were two at the saved baseline, two after saved s2idle, zero during the trial before s2idle and two after trial s2idle. No downstream devices enumerated in these samples.

The owner marked the initial USB enumeration check failed. The saved kernel `876e1144` and saved Stage 2 were restored with successful GRUB boot, empty next entry, Enforcing SELinux and zero failed units. The initial saved-return readback also showed zero USB roots. A later readback of that same saved boot found both root hubs, which the kernel registered 403 seconds after boot. The planned comparison with a known-good downstream peripheral remains open.

Lab evidence is retained in `traces/boot/20261211-edge-promote/j413-p1116-8a8ef56f`.

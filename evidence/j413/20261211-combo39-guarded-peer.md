# J413 Combo39 guarded peer boot

The lab booted the signed Combo39 kit on a J413 with Linux source `9339a405c7e7e1f495aad7a4927be324c026b8fd`, trial boot `ae783099`, and the paired J413 Stage 2 SHA-256 `2cb33dd5b67852395c1553d9b187843990feec901951b8ee2b9607f95c21aae5`.

All three G14G GPU runs passed, and the internal display and both display-controller checks passed before and after one 21-second s2idle wake. Wi-Fi connectivity remained available and the trial reported zero kernel oopses or DART faults. The lab returned to saved kernel `876e1144deec`, confirming boot success, no next boot entry, SELinux Enforcing, active speaker protection and zero failed units.

During the first reboot, USB-C port 1 switched from host/source to device/sink. The reported USB root count was two on the saved baseline, zero on the trial and zero after the saved return. No downstream peripheral was connected during these observations. USB peripheral qualification remains open.

Lab evidence is retained in `traces/boot/20261211-m2combo39/j413-m2combo39`. [Exact Linux source](https://github.com/aurora-silicon/linux/commit/9339a405c7e7e1f495aad7a4927be324c026b8fd)

# J316s guarded Edge USB gate

A guarded one-shot on J316s tested Linux `eb9e415e3b1f88b404404620753ef3b8322cf94a` against saved Linux `8b06c2ba`. Both used Aura Stage 2 `d25b81542a13`. The saved baseline had two USB host roots before and after RTC wake. The trial had zero at both samples. Port 0 changed from host to device, and no downstream USB device enumerated in either arm. Both arms passed RTC wake, three GPU smoke runs and both Mesa smoke cases. The USB gate failed and promotion stopped. [Edge kernel build](https://github.com/aurora-silicon/linux/actions/runs/48840054236)

The operator restored saved Linux and Stage 2 `56721edc`, verified a successful boot with no queued one-shot and zero failed units, and released the machine. The initial saved return showed device roles and zero roots. A later sample on the same saved boot showed two roots with port 1 in host role. A matched-role USB comparison remains open.

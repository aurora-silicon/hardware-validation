# J615 guarded Edge USB gate

A guarded one-shot on J615 tested Linux `eb9e415e3b1f88b404404620753ef3b8322cf94a` against saved Linux `923daa93ee74`. Both used Aura Stage 2 `d25b81542a13`. The saved baseline had two USB host roots before and after RTC wake. The trial had zero at both samples. Port 0 changed from host to device, and no downstream USB device enumerated in either arm. Both arms passed RTC wake, three GPU smoke runs and both Mesa smoke cases. The USB gate failed and promotion stopped. [Edge kernel build](https://github.com/aurora-silicon/linux/actions/runs/48840054236)

The operator restored saved Linux and Stage 2 `828a03db`, verified a successful boot with no queued one-shot and zero failed units, and released the machine. The first saved return also had zero USB roots. A matched-role USB comparison remains open.

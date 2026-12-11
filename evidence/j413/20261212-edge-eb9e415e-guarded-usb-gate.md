# J413 guarded Edge USB gate

A guarded one-shot on J413 tested Linux `eb9e415e3b1f88b404404620753ef3b8322cf94a` against the saved Linux `38bfb6b2bd37`. Both used Aura Stage 2 `d25b81542a13`. The saved boot enumerated two USB host roots before and after RTC wake. The trial enumerated zero at both samples. USB-C port 2 reported host role on the saved boot and device role on the trial. No downstream USB device enumerated in either first sample. The USB gate failed and promotion stopped. The role difference leaves the cause of the missing host roots open. [Edge kernel build](https://github.com/aurora-silicon/linux/actions/runs/48840054236)

Both boots passed RTC wake, all three GPU smoke runs and both Mesa smoke cases. Each inventory reported a connected display and ten video nodes.

The operator restored the saved kernel and Stage 2 `966f61ce`, verified a successful normal boot with no queued one-shot and zero failed units, and released the machine. The saved return also showed zero USB host roots with device role on port 2. A matched-role USB comparison remains open.

A later operator inventory on the same saved boot showed two roots with port 2 back in host role. The recovery occurred without another boot.

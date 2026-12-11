# J713 guarded Edge USB gate and saved-state return

A guarded one-shot on J713 tested Linux `eb9e415e3b1f88b404404620753ef3b8322cf94a` with Aura Stage 2 `d25b81542a13`. The saved baseline on Linux `3ab95c81a636` had two USB host roots. The trial showed zero at its first sample and zero after suspend and wake. Both checks failed the USB promotion gate. The trial also recorded one AOP voice-trigger state-read error, absent from the baseline log. [Edge kernel build](https://github.com/aurora-silicon/linux/actions/runs/48840054236)

The operator restored the saved Linux kernel and Stage 2 image `84829e36`, verified a successful normal boot with no queued one-shot entry and zero failed units, and released the machine. The first saved return also showed zero USB roots with device-role ports. That return leaves the cause of the topology difference open. A matched-role USB test remains with the hardware owner.

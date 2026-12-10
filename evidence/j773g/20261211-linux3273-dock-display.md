# Linux #3273 J773g dock display on firmware 27.2

On J773g (T8132 M4 Mac mini), the contributor tested a stack carrying `168263e9f741dca0576cc538fd4965ff488d233d` on main `7a5c46f5` with other in-flight changes. The 4K display through the rear TB5 dock was connected and accepted 3840×2160 at 60 Hz alongside the running desktop. The scoped log had zero DCP swap timeouts and no WARN, oops or BUG. Dock-lit s2idle completed 3/3 cycles.

The same contributor reported intermittent dock-lit deep-wake failures and routed the framebuffer damage and early-resume cases separately. The passing display and s2idle row leaves those deep-sleep results open.

[Contributor dock-display result](https://github.com/aurora-silicon/linux/pull/3273#issuecomment-7599533851) · [Dock-lit framebuffer follow-up](https://github.com/aurora-silicon/linux/pull/5558)

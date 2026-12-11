# Linux #5726 Touch Bar video-mode restore on J293

The author tested the display driver built from Linux `105323e8ad4208aa0bceaf76cf502a89823cef08` on J293 (T8103). The deep-sleep cycle restored video-mode scanout after display pipe power loss. The machine owner confirmed visible Touch Bar rendering, the connector and daemon remained active, and the system reported zero failed units.

A separate lab build forced video-mode reinitialization to fail. DCS frame transfers kept the Touch Bar working after power loss, and that run also reported zero failed units. [Author validation](https://github.com/aurora-silicon/linux/pull/5726)

## Retest after the command-scanout reset fix

The author tested the in-tree display module at Linux `54e355327842a2dc0a8fea51be1065c7215d84e2` on J293. A 30-second deep sleep preserved the boot and restored video-mode scanout. The hardware vblank counter rose by 480 across resume and a further 237 in four seconds after restarting the Touch Bar daemon. The author verified visible redraws, zero new errors and zero failed units. The kernel image and board DTB matched the stock build. [Exact-head J293 validation](https://github.com/aurora-silicon/linux/pull/5726#issuecomment-7638009274)

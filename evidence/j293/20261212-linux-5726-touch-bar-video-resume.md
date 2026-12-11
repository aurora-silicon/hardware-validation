# Linux #5726 Touch Bar video-mode restore on J293

The author tested the display driver built from Linux `105323e8ad4208aa0bceaf76cf502a89823cef08` on J293 (T8103). The deep-sleep cycle restored video-mode scanout after display pipe power loss. The machine owner confirmed visible Touch Bar rendering, the connector and daemon remained active, and the system reported zero failed units.

A separate lab build forced video-mode reinitialization to fail. DCS frame transfers kept the Touch Bar working after power loss, and that run also reported zero failed units. [Author validation](https://github.com/aurora-silicon/linux/pull/5726)

# J516c display power in the earlier Linux #5675 trial

The author measured a J516c MacBook Pro (T6031) with firmware 27.2, Hyprland in 10-bit HDR mode and Chrome using Wayland color management. With a full-screen PQ fill targeting 10 nits, display power fell from 25.82 W before the change, when the fill clipped to white, to 10.99 W after clearing the inherited layer color curve. The author saw no DCP errors, crashes or timeouts during the first HDR switch. SDR and HDR were also checked visually. [Author hardware report](https://github.com/aurora-silicon/linux/pull/5675)

The author used an earlier downstream revision. The public report gives no tested commit ID. Native validation of PR head `d127a8ebff5de5f8a142d3d970e5b6d39f2fd61e` remains pending.

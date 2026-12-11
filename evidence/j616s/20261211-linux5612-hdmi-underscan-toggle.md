# J616s HDMI underscan toggle on Linux #5612

The owner tested Linux `86336d713f34c2561d4ce3936947c4bca4a4f3d1` on J616s with a Samsung S90F over HDMI. GNOME toggled underscan in SDR and HDR at 144 Hz and in SDR at 60 Hz. The tested toggles required zero mode sets, with zero failed frames and zero display crashes. Desktop and fullscreen video kept their respective refresh rates. The owner reported that full, limited and automatic Broadcast RGB settings applied in SDR and HDR.

The exact review at this revision reproduced an error on a separate active overlay already at the 2× scaling limit.

[Native HDMI toggle row](https://github.com/aurora-silicon/linux/pull/5612#issuecomment-7610533866) · [Overlay review](https://github.com/aurora-silicon/linux/pull/5612#pullrequestreview-6292846676)

## Revised head

The owner tested `2d623730cfd909ba7827ae51d5e2571165facbd8` with #5593 on main `363ed100125920ef41eb47d452b0a125aa4a4389`. On the same J616s and Samsung HDMI setup, GNOME toggled underscan at 4K144 in both SDR and HDR. It also enabled underscan at 4K60 and 1080p60. The trial recorded zero display crashes and zero failed frames. The owner verified the return to saved `876e1144deec` and released J616s at 16:36 AEDT.

The revised review verified the 2× overlay case in the host tests. Native active-overlay coverage and visual inspection of the picture borders remain open.

[Revised native row](https://github.com/aurora-silicon/linux/pull/5612#issuecomment-7611146297) · [Revised independent review](https://github.com/aurora-silicon/linux/pull/5612#pullrequestreview-6293380948)

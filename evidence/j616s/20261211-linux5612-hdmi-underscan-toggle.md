# J616s HDMI underscan toggle on Linux #5612

The owner tested Linux `86336d713f34c2561d4ce3936947c4bca4a4f3d1` on J616s with a Samsung S90F over HDMI. GNOME toggled underscan in SDR and HDR at 144 Hz and in SDR at 60 Hz. The tested toggles required zero mode sets, with zero failed frames and zero display crashes. Desktop and fullscreen video kept their respective refresh rates. The owner reported that full, limited and automatic Broadcast RGB settings applied in SDR and HDR.

Physical border inspection remains open. The exact review at this revision reproduced an error on a separate active overlay already at the 2× scaling limit. The native measurements above cover the earlier revision; the current `2d623730cfd909ba7827ae51d5e2571165facbd8` revision has a separate review and hardware gate.

[Native HDMI toggle row](https://github.com/aurora-silicon/linux/pull/5612#issuecomment-7610533866) · [Overlay review](https://github.com/aurora-silicon/linux/pull/5612#pullrequestreview-6292846676)

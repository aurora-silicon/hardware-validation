# K114s J714s USB-C underscan toggle for Linux #5612

The owner tested `2d623730cfd909ba7827ae51d5e2571165facbd8` on J714s M5 Pro with an Acer QG270 S3 over USB-C at 1920×1080 and 180 Hz. The one-shot build combined main `363ed100`, the exact #5612 revision and #5593.

GNOME toggled underscan successfully in SDR and HDR. Connector readback showed 96 horizontal and 54 vertical border pixels when enabled and the expected disabled state when turned off. The built-in panel exposed no underscan properties. The owner recorded zero failed frames and zero display crashes, verified saved `0bb278a539f2`, and released K114s.

Visual inspection of the actual borders and a native active-overlay test at the scaling limit remain open.

[Exact J714s result](https://github.com/aurora-silicon/linux/pull/5612#issuecomment-7612126500) · [J616s HDMI comparison](https://github.com/aurora-silicon/linux/pull/5612#issuecomment-7611146297) · [Landed kernel source](https://github.com/aurora-silicon/linux/commit/cc3a06af1f1c89b08cb5ac3535fbfe641d1b2e81)

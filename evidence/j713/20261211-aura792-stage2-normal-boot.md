# J713 normal Stage 2 boot for Aura #792

J713 (M4, T8132) booted Linux with exact Aura Stage 2 `272f8d11699ec9332bfffa28ff95ed8c2eb216aa` in a guarded one-shot trial. It ran Edge `7.3.0-3ab95c81a636`, reported zero failed units and returned to the saved default.

The Stage 2 log recorded three watchdog disarms without the new failed-readback message. This row covers normal boot. The late reset in #791 remains open for the J773g owner.

[Exact-head J713 result](https://github.com/aurora-silicon/aura/pull/792#issuecomment-7611208735) · [Late-reset tracker](https://github.com/aurora-silicon/aura/issues/791)

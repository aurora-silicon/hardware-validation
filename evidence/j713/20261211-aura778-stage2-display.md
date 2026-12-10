# J713 Stage 2 display handoff verification for Aura #778

The operator tested Aura head `0203e02679da1ffcb4152b5f4926d352834092f6` merged onto main `e71356c8` in a Stage 2 one-shot on J713 (M4 MacBook Air, T8132, firmware 27.2). The normal kernel and device trees were used.

The boot reached the desktop with the built-in panel lit at 2560×1664. All three display processors bound and the GPU, Wi-Fi, keyboard and trackpad came up. The operator reported zero failed units, kernel errors or display handoff errors. The Stage 2 log showed no refused or colliding memory region. The following boot returned to the byte-identical normal Stage 2.

This run covers the display handoff on M4. J713 does not exercise the G15 GPU checks.

[J713 operator report](https://github.com/aurora-silicon/aura/pull/778#issuecomment-7604539430)

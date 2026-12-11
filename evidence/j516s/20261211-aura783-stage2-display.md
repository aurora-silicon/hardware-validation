# J516s one-shot Stage 2 verification for Aura #783

The operator booted Aura Stage 2 `1.0.0b20-g71ec19f9` at exact head `71ec19f932b44e44f6a5deffa1dee45f36902f1f` once on J516s (M3 Pro, T6030) with the stock Linux `7.3.0-m9305301a4961` kernel.

The built-in display remained enabled at 3456×2234 and the external HDMI display remained enabled at 3840×2160, matching the stock baseline. Both boots recorded one failed speakersafetyd unit and three kernel errors. The trial added no failed units or kernel errors. The next boot returned to stock Stage 2 `1.0.0b20-g10f2289c` on the same kernel.

This receipt covers the Stage 2 display regression check.

[J516s operator report](https://github.com/aurora-silicon/aura/pull/783#issuecomment-7604367366)

# J873g Mesa #2413 occlusion-query availability

The contributor compared Mesa `6f1dc33d8677` with exact head `97a8cb738b2bf5937eb5433e4dcb3f4535772f1a` on one J873g boot of `7.3.0-aurora-j873-ave+`. The 800-case dynamic-rendering list rose from 754 to 800 passes. The occlusion-query list passed 441/441 on both arms. The contributor reported zero regressions and zero new GPU fault lines.

[Exact-head hardware comparison](https://github.com/aurora-silicon/mesa/pull/2413)

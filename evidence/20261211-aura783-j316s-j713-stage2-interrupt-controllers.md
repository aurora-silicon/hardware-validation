# J316s and J713 Stage 2 comparison for Aura #783

Both Macs booted Linux once with Aura Stage 2 at `71ec19f932b44e44f6a5deffa1dee45f36902f1f` (`1.0.0b20-105-g71ec19f9`). The owner reported no Stage 2 exceptions, then verified the return to the saved entries.

J316s (M1 Pro) initialized AIC2 with 1,806 IRQs and reported zero failed units on Edge `7.3.0-8b06c2bae9f9`. J713 (M4) initialized AIC3 with 2,048 IRQs on Edge `7.3.0-3ab95c81a636`. Its `geoclue.service` startup timed out on the trial and the following saved boot. A cold start with an early interrupt pending remains unmeasured.

[Exact-head operator report](https://github.com/aurora-silicon/aura/pull/783#issuecomment-7611060821)

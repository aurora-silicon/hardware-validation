# J873g Mesa #2454 precise depth and stencil stores

The author tested Mesa `377fb3ee4afad603a099e44429c76de152f42a30` on J873g (T8152, G18G) with kernel release `7.3.0-aurora-j873-g18pds+`, which includes [Linux #5683](https://github.com/aurora-silicon/linux/pull/5683) and advertises feature bit 56. Compared with Mesa `e44465f294a`, GPU time decreased from 26.81 to 24.09 ms for store-op discard and from 26.95 to 24.03 ms for cross-pass dead-store elision. The tile-buffer overflow check passed with the expected green pixel. CTS recorded 1,667 passes and zero failures, warnings or GPU faults.

On the saved kernel `7.3.0-aurora-j873-ave+` with bit 56 clear, the same Mesa head passed 54/81 separate depth/stencil access and 22/54 early-fragment checks with zero failures, warnings or GPU faults. [Author measurements](https://github.com/aurora-silicon/mesa/pull/2454)

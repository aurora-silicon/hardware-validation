# J813 E4M3 cooperative-matrix reduction comparison

On J813 (M5, G17G C0) at Mesa `1cffecb82c9e110e65f8d47afd29791dfe102619`, the reporter reproduced all 72 CTS sum-reduction failures across row, column, row-and-column, and 2×2 variants. The 72 minimum-reduction controls passed.

A standalone 8×8 row-sum check matched the reporter's pairwise E4M3 rounding reference on all eight inputs. The changed-dimension tests reported a pass with the shader unused when the output dimensions were unsupported. The standalone comparison covers the eight tested inputs. Independent reference and tolerance review remains open in [Mesa #2416](https://github.com/aurora-silicon/mesa/issues/2416).

[J813 native results](https://github.com/aurora-silicon/mesa/issues/2416#issuecomment-7610162111) · [Reference review routing](https://github.com/aurora-silicon/mesa/issues/2416#issuecomment-7610205155)

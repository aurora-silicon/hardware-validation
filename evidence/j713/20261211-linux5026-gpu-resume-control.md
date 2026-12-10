# J713 GPU suspend control for Linux #5026

The operator tested exact Linux candidate `225b9bfa6a028c6eea898aff81fe7daf4d9c00bb` on J713 (M4 MacBook Air) with firmware 27.2. All four 3,000-frame vkcube runs passed, two before and two after 2/2 s2idle cycles. The operator observed zero GPU faults, kernel warnings or failed units and verified return to the saved boot.

This is the separate M4 regression control. Its GPU does not use the candidate's new J700 path.

[J713 operator report](https://github.com/aurora-silicon/linux/pull/5026#issuecomment-7604017066)

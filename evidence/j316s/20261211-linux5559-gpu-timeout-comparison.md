# J316s GPU timeout comparison for Linux issue #5559

The operator compared the saved Linux `7.3.0-a83e69cc592b` kernel with a `7.3.0-gxb1211d` test kernel on J316s (M1 Pro) with firmware 13.5.

The saved kernel reported 43 GPU timeouts across 20 runs. All 20 runs had at least one timeout. The test kernel reported zero timeouts and zero failed cases over 20 runs. The test kernel was a multi-change build with a local experimental change, and the follow-up PR is on the driver's owner route.

[J316s operator report](https://github.com/aurora-silicon/linux/issues/5559#issuecomment-7605659232)

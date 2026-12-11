# J316s Mesa #2016 Gallium A/B

The operator compared Mesa head `0b470a45847764a88c60cfd1431f0ace7b4bf324` with base `fcf371a16531` on the M1 Pro (G13S) using Fedora 45 release overlays and Edge kernel `7.3.0-a83e69cc592b`.

All 28,991 GLES2/3/31 cases matched: 28,911 passes, 18 quality warnings and 62 unsupported. An additional 8,153 general GL cases also matched: 7,824 passes, six warnings and 323 unsupported. The operator reported zero GPU firmware crashes.

[Exact-head operator report](https://github.com/aurora-silicon/mesa/pull/2016#issuecomment-7607096813)

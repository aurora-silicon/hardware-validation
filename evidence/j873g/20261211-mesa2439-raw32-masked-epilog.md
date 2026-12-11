# J873g masked raw32 MRT epilogs on Mesa #2439

The author tested Mesa `94eb77563e32e5a6778df9004ea786c44ca5cd67` against `b9dd1cf063edd381a1a46b10ccbe12ae84623a0e` on J873g, an M6 Mac mini with a G18G B1 GPU, using saved Linux `7.3.0-aurora-j873-ave+ #1`. Native Asahi reported 289 passes, one skip and zero failures, including the new tilebuffer and masked-epilog fixtures. [Author hardware report](https://github.com/aurora-silicon/mesa/pull/2439)

All 168 Vulkan pipeline colour-write-enable cases passed, up from 56 in the baseline. The author reports 112 newly passing cases, zero regressions and zero GPU faults. The hardware result covers G18G.

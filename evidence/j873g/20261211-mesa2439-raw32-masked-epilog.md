# J873g masked raw32 MRT epilogs on Mesa #2439

The author tested Mesa `94eb77563e32e5a6778df9004ea786c44ca5cd67` against `b9dd1cf063edd381a1a46b10ccbe12ae84623a0e` on J873g, an M6 Mac mini with a G18G B1 GPU, using saved Linux `7.3.0-aurora-j873-ave+ #1`. Native Asahi reported 289 passes, one skip and zero failures, including the new tilebuffer and masked-epilog fixtures. [Author hardware report](https://github.com/aurora-silicon/mesa/pull/2439)

All 168 Vulkan pipeline colour-write-enable cases passed, up from 56 in the baseline. The author reports 112 newly passing cases, zero regressions and zero GPU faults. The hardware result covers G18G.

## Integrated exact retest

The author reran on `fefaa260f45d3d78be10cdce321c4b4b0298ed7d` against its integrated base `24c79b2ac600f3394a3ca6235dd0bf5e8f919025`, on J873g with the same saved kernel. Native Asahi reported 289 passes. The colour-write-enable cases again rose from 56 to 168 of 168 passing, with 112 newly passing, zero regressions and zero GPU faults. Both shared MRT test files match the independent conflict resolution, and the hosted integrated Asahi suite passed. [Author's integrated hardware report](https://github.com/aurora-silicon/mesa/pull/2439#issuecomment-7620242720) [Hosted test job](https://github.com/aurora-silicon/mesa/actions/runs/48780276785/job/149966583166)

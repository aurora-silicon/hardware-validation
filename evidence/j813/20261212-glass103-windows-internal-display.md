# J813 Windows internal display recovery with Glass #103

The [contributor’s hardware report](https://github.com/aurora-silicon/Glass/pull/103#issuecomment-7643638129) covers the 13-inch M5 MacBook Air running Windows 11 Pro ARM64 25H2 build 26200.10248 with Aura `ceb4f658` and Mu `b30d51a4`. The signed driver matched the build on disk. The boot profile and the other 23 driver files were held constant.

With a 66,519,040-byte mapping, Glass `0e4aca80` selected the larger panel profile. DCP startup failed with cause −332 and the GPU reported Code 43. At [Glass `09bf35b7172ee1bb804561171408584c6ba48db1`](https://github.com/aurora-silicon/Glass/pull/103), a fresh DCP session ran with GPU status 0 and direct scanout at 2560×1664. DWM and Explorer retained hardware acceleration through D3D12 copy, compute and indexed draw readbacks at feature level 11_0. The existing CPU diagnostic Code 10 remained.

This result covers the Windows internal display on J813. J815 was untested in this report. Linux display status is unchanged.

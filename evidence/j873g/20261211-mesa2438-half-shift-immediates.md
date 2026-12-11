# J873g 16-bit shift immediates on Mesa #2438

The author tested Mesa `0d68b20c66c8be3853e142786062a8ff4dd355a6` on a J873g M6 Mac mini (G18G B1) with its saved kernel `7.3.0-aurora-j873-ave+ #1`. The native Asahi suite reported 289 passes, one skip and zero failures, including the 16-bit shift immediate regression test. [Author hardware report](https://github.com/aurora-silicon/mesa/pull/2438)

The author reports all 12,288 Vulkan SPIR-V bitfield CTS cases passed, up from 8,192 at the measured comparison revision `b9dd1cf063edd381a1a46b10ccbe12ae84623a0e`. The run recorded 4,096 newly passing cases, zero regressions and zero GPU faults. The comparison revision predates the candidate's direct parent `82fd5cb290c426d7fea12624a8d83618d200f080`, which landed a separate layered MSAA background change.

The fixture exercises the preserved immediate-one form in both G17P and G17G compiler modes. The author reported live CTS results for J873g.

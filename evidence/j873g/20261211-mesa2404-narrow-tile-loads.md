# J873g Mesa #2404 narrow tile loads

The contributor compared Mesa `d2ff59c05d735ad13ec02bdaf4d1432a7336500f` with exact head `4f83c33414b2f8ffdf53f425090db8c5dddc317a` across 60 Vulkan CTS groups on the same J873g boot of `7.3.0-aurora-j873-ave+`. Passes rose from 17,144 to 17,159, failures fell from 66 to 51, and packer refusals fell from 15 to zero. There were 3,999 unsupported cases in each arm, zero new failures and zero GPU faults.

Five cases recovered in each of the monolithic, fast-linked library and pipeline-library dual-source blending groups. The wider run still had 51 failures on the candidate.

[Exact-head hardware report](https://github.com/aurora-silicon/mesa/pull/2404#issuecomment-7608153764)

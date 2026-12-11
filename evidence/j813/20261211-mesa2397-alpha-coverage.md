# J813 Mesa #2397 multisample alpha-to-coverage control

The operator tested a release build of Mesa #2397 at `41810ab60004659d087aec47f812fe117416d403` with assertions and the shader cache disabled. The J813 boot used kernel `7.3.0-aurora-j813-mlvnr+`, boot `e1c11361-8893-4ba6-b232-1b582ad4b0c6`.

The supported alpha-to-coverage, alpha-to-coverage with alpha-to-one and alpha-to-one cases passed 35/35, with zero GPU faults.

[Exact-head operator report](https://github.com/aurora-silicon/mesa/pull/2397#issuecomment-7606036322)

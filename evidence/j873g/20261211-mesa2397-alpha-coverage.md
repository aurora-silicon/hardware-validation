# J873g Mesa #2397 multisample alpha-to-coverage

The operator tested a release build of Mesa #2397 at `41810ab60004659d087aec47f812fe117416d403` with assertions and the shader cache disabled. The J873g boot used kernel `7.3.0-aurora-j873-ave+`, boot `b96f1d63-3238-4081-9669-b22c67517af5`.

The alpha-to-coverage with alpha-to-one group and the alpha-to-coverage group passed 16/16 and 9/9 supported cases across monolithic, fast-linked-library and pipeline-library modes. The operator reports that these groups contain 21 previously failing cases. The wider multisample group passed 192/192 supported cases, with zero GPU faults.

[Exact-head operator report](https://github.com/aurora-silicon/mesa/pull/2397#issuecomment-7606036322)

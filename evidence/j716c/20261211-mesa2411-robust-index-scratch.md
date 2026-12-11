# J716c Mesa #2411 robust-index scratch

The contributor reported 506/506 targeted Vulkan CTS passes on J716c for the logic at Mesa `9f6e87afccef7333f8706470da94585b4c94d852`. The hardware build used the preceding `83baa6cd349d` revision, with the same logic after the rebase. The exact rebased head passed 474/474 host tests.

The three-round native game replay reported 0.52% higher FPS and 0.44% lower compute time. The contributor saw zero visual pops and zero GPU faults.

[Contributor J716c and host checks](https://github.com/aurora-silicon/mesa/pull/2411)

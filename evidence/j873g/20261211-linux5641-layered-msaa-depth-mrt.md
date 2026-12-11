# J873g layered multisample depth/stencil and MRT on Linux #5641

The contributor tested kernel `1b35d6d64a725341cb52eee2375435980c824a94` on J873g (M6 Mac mini, G18G B1) with a one-shot boot of `7.3.0-aurora-j873-g18lmsaa+`. The prior baseline rejected layered multisample commands during render admission. [Contributor hardware report](https://github.com/aurora-silicon/linux/pull/5641)

On the candidate, all 188 supported cases in the 828-case six-layer depth/stencil selection passed. The broader 2x/4x depth/stencil resolve run excluding D24 passed all 5,480 cases. Multiview passed all 835 supported cases, and the m10 resolve selection passed all 2,196 supported cases. The six-layer selection is reported separately from the broader depth/stencil count.

The separate 2x/4x layered 48-byte MRT trial combined the exact kernel with a layered-MSAA Borealis build. The contributor reports 2,928 non-spilling layered resolve cases passing, with zero device losses, GPU faults or kernel refusals. No failed systemd units, kernel warnings or GPU faults were observed across the session. The contributor restored the saved default `7.3.0-aurora-j873-ave+ #1`.

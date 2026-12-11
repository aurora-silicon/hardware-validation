# J713 and K114s terminal vertex output comparison for Mesa #2418

GX-ROWS compared `31e8d9acbe835319650924e333f5b0ec0a34a0f4` against `176650f661ba1a594fd9afb5c49b015b6585e8ba` with per-process Fedora 45 overlays and shader caching disabled. J713 (M4, G16G) ran Edge `7.3.0-3ab95c81a636` and K114s (M5 Pro, G17S) ran Edge `7.3.0-0bb278a539f2`. Each arm used the same 48,562-case graphics CTS list. Neither Mac reported a GPU firmware crash.

J713's vertex constant program fallback count dropped from 56 to zero. Both arms had 39,774 passes, zero failures and 8,788 unsupported. K114s reported zero fallback lines on both arms and four versus six failures in the broad run. In the targeted transform-feedback repeats, the shipped Mesa had eight failures in 528 case executions, the base had 17 in 396, and the candidate had 12 in 396. The intermittent transform-feedback failures remain open in #2419.

[Exact-head hardware comparisons](https://github.com/aurora-silicon/mesa/pull/2418#issuecomment-7610663153) · [Transform-feedback query issue](https://github.com/aurora-silicon/mesa/issues/2419)

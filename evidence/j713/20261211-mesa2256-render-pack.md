# J713 Mesa #2256 render-pack control

The operator compared Mesa `8af79d3613bb4df67ab20efdb8afc40a08eaafc7` with its #2218 stack parent `c49c6bb21861` on J713 (G16G B0) using matched Fedora 45 release overlays and kernel `7.3.0-3ab95c81a636`. In the suspend/resume list, 318 passed and 240 were unsupported on each arm. In the sampled dynamic-rendering and depth/stencil groups, 15,677 passed and 8,886 were unsupported on each arm. All 25,121 outcomes matched, with zero GPU firmware crashes.

[Exact-head operator report](https://github.com/aurora-silicon/mesa/pull/2256#issuecomment-7607320490)

# J713 Mesa #2277 CDM flush regression control

On J713 (G16G B0), the operator tested Mesa head `abeb1e6be2260f766bcdfce599d272b603013e57` against `38a2b82d92e0`, using matched Fedora 45 release overlays and Edge kernel `7.3.0-3ab95c81a636`.

The targeted list matched all 81,952 outcomes, with 43,278 passes and 38,674 unsupported cases on both arms. In the 26,595-case general Vulkan list, one timeline semaphore case failed on base and passed on head. The remaining results matched and the operator reported zero GPU firmware crashes. This was a correctness comparison, with flush savings left unmeasured.

[Exact-head operator report](https://github.com/aurora-silicon/mesa/pull/2277#issuecomment-7607675903)

# Mesa #2373 indirect acceleration structures on J813

On J813 (13-inch M5 MacBook Air, G17G C0), the contributor tested Mesa `541cb729bce5fe2f6c4a1e5d0f6aa4e7d639f681` and confirmed that Vulkan exposed `accelerationStructureIndirectBuild`.

The indirect acceleration-structure CTS selection passed all 154 cases, split into 77 builds and 77 updates. Selected acceleration-structure tests passed 220 of 362, and the ray-query acceleration-structure selection passed 364 of 546. The remaining 142 and 182 cases were unsupported. Ray-tracing pipeline miscellaneous passed 111 of 113, ray-query miscellaneous passed 52/52, and ray-tracing indirect built-ins passed 14/14. The report records zero CTS failures and zero GPU faults. The Asahi suite reported 287 passes and one skip.

[Exact-head contributor measurements](https://github.com/aurora-silicon/mesa/pull/2373)

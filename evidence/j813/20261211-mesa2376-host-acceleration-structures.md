# Mesa #2376 host acceleration-structure commands on J813

On J813 (13-inch M5 MacBook Air, G17G C0), the contributor reports testing Mesa `f61db4ec3d0d49277d9a6121743f5e6d8fde8ad7` in a release build. Vulkan exposed `accelerationStructureHostCommands`. The selected Vulkan CTS cases passed 1532/1532 without unsupported cases or failures. The seven ray-tracing pipeline groups passed 410 cases and the three ray-query groups passed 1122 cases. The Asahi suite reported 287 passes and one skip, with the host acceleration-structure lifetime test passing for both GEN1 and M5. The report records zero GPU faults.

The combined host-built capture/replay cases remain to be tested with Mesa #2375. [Exact-head contributor result](https://github.com/aurora-silicon/mesa/pull/2376)

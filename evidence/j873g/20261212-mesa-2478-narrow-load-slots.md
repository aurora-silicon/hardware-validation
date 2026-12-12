# J873g G18G narrow device-load slot batching

The contributor tested exact Mesa `554a6e618fd813a046b55e4d6be83bb1a410c452` on a Mac mini M6 (J873g, G18G B1, Borealis). Two interleaved A/B rounds ran with the Mesa shader cache disabled. [Author hardware report](https://github.com/aurora-silicon/mesa/pull/2478)

| Stage | F16 runtime | I16 runtime | I8 runtime |
| --- | ---: | ---: | ---: |
| Fragment | −7.9% | −8.4% | −5.1% |
| Compute | −6.9% | −2.9% | −5.2% |

Framebuffer hashes and compute output XORs matched. The shipped vertex shader binary was byte-identical. An experimental build that also joined vertex loads was 3.4% slower on the 16-load vertex case.

Vulkan CTS reported 3,178 passes, zero failures, 120 unsupported cases and zero GPU faults. The assert-enabled `agx_tests` reported 2,480 passes, one skip and zero failures. Coverage consists of the targeted microbenchmarks and CTS.

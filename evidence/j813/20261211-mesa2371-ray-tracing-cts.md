# Mesa #2371 ray-tracing CTS on J813

The contributor tested J813 (M5 MacBook Air, G17G C0) at `96d158ea6fb55fd5f4ba58b37826627f867a2109`. Across the nine reported Vulkan CTS lists, 1,574 of 1,802 cases passed, 228 were unsupported and zero failed. [J813 hardware report](https://github.com/aurora-silicon/mesa/pull/2371)

| CTS group | Pass | Unsupported |
| --- | ---: | ---: |
| Ray-query position fetch | 60 | 120 |
| Ray-tracing pipeline position fetch | 20 | 40 |
| Shader execution reordering | 56 | 6 |
| Shader group handles | 72 | 0 |
| Pipeline library | 301 | 0 |
| Ray-query builtins | 516 | 0 |
| Ray-tracing pipeline builtins | 386 | 60 |
| Ray-query miscellaneous | 52 | 0 |
| Ray-tracing pipeline miscellaneous | 111 | 2 |

The contributor reported no GPU faults and 287 Asahi suite passes with one skip. These results cover the listed CTS groups on J813.

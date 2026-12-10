# Mesa #2371 replacement ray-tracing results on J813

On J813 (13-inch M5 MacBook Air, G17G C0), the contributor tested `6b2ed363607f62f800a5878cc39ded7dbc096808` in a release build. The Asahi suite had 287 passes, one skip and zero failures. The report records zero GPU faults.

| Vulkan CTS group | Passed | Unsupported |
| --- | ---: | ---: |
| Ray-query position fetch | 60 | 120 |
| Ray-tracing pipeline position fetch | 20 | 40 |
| Ray-tracing invocation reorder | 56 | 6 |
| Pipeline library group handles | 72 | 0 |

All 208 executed cases passed. The wider selections in the PR were run at the earlier `96d158ea6fb5` head. The replacement's non-M5 layout and clearing changes and the three advertised extensions remain on the upstream review route. [Exact replacement report](https://github.com/aurora-silicon/mesa/pull/2371#issuecomment-7600052796)

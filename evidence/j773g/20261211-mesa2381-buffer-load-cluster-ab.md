# J773g CTS comparison for Mesa #2381

The operator ran a J773g M4 Mac mini A/B against Mesa base `5c2cb66c71cd` and exact candidate `91894e088064c9b41232498292a10a693a6e8e79`. Both arms used Linux `7.3.0-j773g-main4`, VK-GL-CTS 1.4.7.1, the Apple GPU ICD and shader cache disabled. The selection covered robustness, SSBO, UBO, vertex input and API smoke.

Each arm recorded all 162,220 selected cases, with 140,550 passes and 21,670 unsupported cases. There were zero failures, changed statuses, GPU fault lines, recoveries or refusals. The evidence covers the J773g run and is separate from the consolidated J716c stack.

[J773g operator report](https://github.com/aurora-silicon/mesa/pull/2381#issuecomment-7602049648)

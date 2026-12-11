# J813 Mesa #2410 multisample MRT control

The contributor ran exact Mesa `bc4c86995c1d7caafcfafd02e8f9ecd6b9b71d5d` on J813. The Vulkan CTS sweep passed all 252 supported cases with zero failures. It covered 140 local-read, 50 framebuffer-attachment, 14 alpha-to-coverage and 48 sample-mask cases.

The assertion-enabled build passed all five submitted compiler and library suites.

[Exact-head hardware report](https://github.com/aurora-silicon/mesa/pull/2410)

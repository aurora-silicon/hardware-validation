# J274 Mesa #2448 depth and stencil attachment access

The author reports testing Mesa `24049d58fd1c0b7d9bc1b9a7061408b514a222e5` on J274 (T8103, G13G), kernel `7.3.0-j274-sleep+`. The depth and stencil separate-access group improved from 0 to 54 passing cases out of 81 against base `57747eef943`. The remaining 27 cases used an unsupported D24 format. The author reported zero failures, regressions and GPU faults.

The exact-head regression measurements report 4/4 maintenance7 API cases, 4,295/18,117 renderpass2 depth/stencil resolve cases, 424/1,662 primary dynamic-rendering depth/stencil resolve cases and 116/151 fragment operation cases passing, with zero failures across the listed groups. [Author results](https://github.com/aurora-silicon/mesa/pull/2448)

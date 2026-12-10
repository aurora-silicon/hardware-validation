# Mesa #1969 image atomics on J616s

The contributor reports tests at Mesa `74a8188c0beb05dbaa127fc806ec502cab93427b` against `aurora-wip` base `b403d99d8` on the J616s MacBook Pro (M4 Pro, T6040), kernel `7.3.0-m4.269`, and Mesa's G17P runtime profile.

The hardware image-atomic test passed three release runs and one debug run. Each result covered 4,032 exact texels, plain image load/store, no torn reads and the exact buffer-atomic sum. The targeted Vulkan CTS selections had zero failures, with 1,496 image-atomic, 9,336 robustness and 326 sparse-resource passes. In a separate 5,597-case comparison, 805 cases moved from unsupported to passing and other statuses held. Fourteen targeted vkd3d-proton cases moved from skipped to passing. The report records zero GPU recoveries and a pre-existing `speakersafetyd` boot failure outside the GPU run.

Earlier J700 and J516s results used Mesa `bec3fd96b`. The draft still requests a J700 rerun at the current head. [Contributor measurements](https://github.com/aurora-silicon/mesa/pull/1969)

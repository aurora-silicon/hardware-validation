# J713 Vulkan and GL comparison for Mesa #2121

The operator compared Mesa candidate `b65b4d5529df2412f9a398917e7fd8562493bed7` with base `5c2cb66c71cd` on J713 (M4 MacBook Air, G16G), across 86,106 Vulkan and GL/GLES cases.

The operator found no regression. Four timeline semaphore cases differed, with two changes in each direction. The operator observed run-to-run resource errors in this group on baseline runs as well. The other lists matched. This was a G16G correctness comparison. G17P and performance were outside the run.

[J713 operator report](https://github.com/aurora-silicon/mesa/pull/2121#issuecomment-7603707376)

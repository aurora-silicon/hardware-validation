# K114s native bounded SSBO comparison for Mesa #2421

K114s M5 Pro ran Mesa `ef7e82bab123e25390c2625398c928c4823f33bd` against the baseline on the same 25,210-case Vulkan CTS selection used on J713. Outcomes matched on every case. Both arms recorded 18,190 passes, 7,012 unsupported and eight failures in the known FP8 matrix-sum cases. The lab observed zero GPU crashes.

[Exact K114s hardware report](https://github.com/aurora-silicon/mesa/pull/2421#issuecomment-7612745955) · [Known FP8 failures](https://github.com/aurora-silicon/mesa/issues/2416)

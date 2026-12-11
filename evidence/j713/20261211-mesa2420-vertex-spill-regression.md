# J713 vertex spill regression for Mesa #2420

J713 G16G ran Mesa `60a062a4434edb6ad649e718eb65881305f7148c` against base `83742aa825b261ea7cdef8477345a4a155f9dc75`. In the 10,963-case forced-spill comparison, the candidate fixed both baseline failures and introduced 385 new failures.

Both base repeats passed all 385 affected cases. The candidate repeats failed 384 and 383. In the repeat with 383 failures, 374 were pipeline refusals from the vertex shader packer and nine produced an incorrect result. A separate 5,481-case default-mode subset had zero failures on either J713 arm. The owner observed zero GPU crashes. The existing J700 default-mode regression and merge hold remain open.

[Exact J713 result](https://github.com/aurora-silicon/mesa/pull/2420#issuecomment-7612235116) · [J700 default-mode comparison](../j700/20261211-mesa2420-vertex-spill-copy.md)

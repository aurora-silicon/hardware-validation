# J716c Mesa #2399 integrated scheduler control

The contributor reports 648/648 targeted Vulkan CTS passes on J716c (M5 Max) under `7.3.0-daily13+`, with zero GPU errors. The build integrated the #2399 scheduler changes with the #2377 transient-slot fix. The headless replay measured 1.97% less compute time and 1.21% less summed GPU time in that integrated comparison. The reported warm Cyberpunk run measured 67.39 versus 66.38 FPS, with zero reported GPU faults or one-frame artifacts.

The tested integration SHA and the standalone hardware A/B at Mesa #2399 head `e72023662f035f78d78abebdf5d192aa1cba2384` remain unavailable. The source review's pixel-interlock finding is tracked on the PR.

[Operator report](https://github.com/aurora-silicon/mesa/pull/2399) · [Source review](https://github.com/aurora-silicon/mesa/pull/2399#pullrequestreview-6291452188)

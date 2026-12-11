# J713 mixed GPU scheduling comparison for Linux issue #5583

The lab reported two device losses in five mixed render and compute runs on the saved Edge build. All five compute-only controls passed.

In a later paired comparison, the candidate scheduling rule completed 14 of 14 mixed runs. The baseline lost the device in three of six runs. The issue report gives these counts as preliminary evidence and leaves exact-head repetition open.

[J713 issue report](https://github.com/aurora-silicon/linux/issues/5583#issuecomment-7604372172)

## Owner resolution

Linux #5589 resolved the original mixed scheduling failure. The owner traced a separate older-Mesa failure to query ordering and confirmed that the installed Mesa contains the #2234 fix. On J713, the installed build passed the affected case five of five times. The owner closed #5583 after the follow-up. GPU recovery after a non-completing job remains tracked under #4180.

[Closed issue and owner disposition](https://github.com/aurora-silicon/linux/issues/5583) · [Mesa query-ordering fix](https://github.com/aurora-silicon/mesa/pull/2234)

## Older Mesa follow-up

J713 reproduced a device loss on its first run with the older Mesa build on matched-DTB one-shot kernel `7ec74e9b1544`. The stack included #5589 at `2558ca35e20c` and thirteen other PR heads. The run reported 342 passes and two failures before the completion-stamp timeout and GPU fail-stop. J713 returned to its saved kernel. The installed Mesa result above covers the newer userspace build.

[Older Mesa follow-up](https://github.com/aurora-silicon/linux/issues/5583#issuecomment-7611985611)

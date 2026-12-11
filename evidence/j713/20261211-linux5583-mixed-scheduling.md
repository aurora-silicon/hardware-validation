# J713 mixed GPU scheduling comparison for Linux issue #5583

The lab reported two device losses in five mixed render and compute runs on the saved Edge build. All five compute-only controls passed.

In a later paired comparison, the candidate scheduling rule completed 14 of 14 mixed runs. The baseline lost the device in three of six runs. The issue report gives these counts as preliminary evidence and leaves exact-head repetition open.

[J713 issue report](https://github.com/aurora-silicon/linux/issues/5583#issuecomment-7604372172)

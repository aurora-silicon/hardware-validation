# Linux #5648 AV1 refresh control on J516s

J516s (M3 Pro, T6030) ran a lean `7.3.0-m3av5648` one-shot based on `f85a5e02aa09` with the patch from `2008db05bc54358f2bbb04511c40738c85b32eda`, verified by patch ID. The AVD decoder exposed the AV1 refresh-frame flags-unused control as read-only with value 1. Across six GStreamer AV1 clips and 660 output frames, the coded and zeroed flag arms had identical frame hashes. Both arms matched the dav1d reference bit for bit.

The trial logged zero new AVD or DART errors. The stock saved boot returned, and the owner recorded matching stock results before the trial. [Native receipt](https://github.com/aurora-silicon/linux/pull/5648#issuecomment-7635954368)

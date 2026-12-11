# J516c Linux #5531 AVE dual-encoder control

On J516c with firmware 27.2, the operator tested an integration build carrying Linux #5531 head `92f928ed3108f6634376987b40fee0bf9ed0e53c` and #5519. The default boot probed both encoder nodes and reported zero DART faults.

With the existing opt-in enabled, H.264 and HEVC encoded with both ffmpeg and v4l2-ctl. The parallel dual-engine run passed 19/19 and reported zero DART faults. This records default probe and opt-in streaming on the reported integration builds.

[Operator report](https://github.com/aurora-silicon/linux/pull/5531#issuecomment-7606913178)

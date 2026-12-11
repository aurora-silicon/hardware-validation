# J713 saved Edge USB root observations

The owner sampled J713 on saved Edge `3ab95c81a636`. The early inventory at 552 seconds showed no USB roots. The later inventory at 2,363 seconds showed both roots. The internal eDP panel was connected and the external DP connectors were disconnected in the later sample.

On a separate saved return after the thermal trial, the boot-success flag was one with an empty next boot entry at 164 seconds. USB roots were absent at that sample. These observations are saved-kernel timing controls. Candidate and downstream USB fixture checks remain open.

[Saved kernel workflow](https://github.com/aurora-silicon/linux/actions/runs/48483219110)

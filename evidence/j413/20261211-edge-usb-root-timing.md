# J413 USB root timing across the Edge trial and saved return

J413 used a guarded kernel-only trial of Edge `84c0668c037fe1c6f32f87058b1c02d5bb748d4f` with the matching live Stage 2. Two USB roots were present before the trial. Neither appeared in the candidate sample before or after a short supported wake, through 352 seconds of uptime. No downstream USB fixture was attached.

On return to saved Edge `5ad369613e0aaf16becb83f6a296e237a15029c7`, both roots were still absent at 375 seconds. The saved kernel registered both near 1,320.4 seconds, briefly deregistered them, then registered them again near 1,322.1 seconds. At 2,211 seconds both were present and the second Type-C port exposed host data role.

The owner verified the saved boot and released J413. The observed recovery took longer than the candidate observation window. A same-duration candidate comparison and the known-good downstream UAS fixture remain open.

[Candidate Edge workflow](https://github.com/aurora-silicon/linux/actions/runs/48711803517) · [Saved Edge workflow](https://github.com/aurora-silicon/linux/actions/runs/48702933790)

# J700 silent audio teardown and GPU recovery on a shared trial boot

The two contributor reports used the same J700 Neo boot `190ee37b` with `7.3.0-neo-stk1+` on base `b60eced5cbdf`. The integration carried Linux #5550 at `32b4141589ecd9f017cbb903fbc2fe7544c37a09` and Linux #5554 at `c5b931be0ebb4258db6dbea71f5747a0848976f3` alongside other changes.

- #5550 silent audio teardown. The operator held a control descriptor into the card disconnect, closed it during teardown and rebound the driver. All 25 controls returned with identical values. The v2 speaker protection session and seat units stayed active. The report records zero volume-lock failures, kernel warnings or failed units. The row covered the control-descriptor lifetime path with audio kept silent. [J700 audio report](https://github.com/aurora-silicon/linux/pull/5550#issuecomment-7601410649)
- #5554 GPU recovery. The contributor reports recovery over five firmware generations while a compositor and an innocent render client remained active. The guilty client alone received device loss. The innocent client completed 6,964 valid frames with zero device losses and zero errors, with 9 in-flight frames interrupted during restart and 6,045 clean frames following it. Vulkan smoke passed before and after the recovery. The report records zero unexpected kernel errors. [J700 GPU report](https://github.com/aurora-silicon/linux/pull/5554#issuecomment-7601435648)

The earlier [J616s backport result](../j616s/20261211-linux5554-gpu-restart-backport.md) used a different build and records its later firmware crash separately.

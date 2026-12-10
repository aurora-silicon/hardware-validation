# J516s ALARM #631 speaker-control recovery

The contributor tested the Arch Linux ARM packages from ALARM #631 head `b05cb56f8f1e7ffe329f83651f8806ad83409df1` on J516s (M3 Pro), kernel `7.3.0-m9305301a4961`. The installed speakerguardd v2 package was alpha.2-20 and the candidate was alpha.2-24. The installed configuration left the card unbind blocked after 15 seconds. With the candidate and the daemon active, unbind completed in 2.002 seconds, rebind succeeded, and all 51 controls returned.

Both package versions completed the contributor's protected-playback check without reported fault, error or protection withdrawal. The speaker-control helper closed and reopened the card control handle on the candidate. The distinct AOP microphone card stayed bound throughout. The row covers the speaker-card lifetime and leaves microphone reopen outside the exercised path.

[J516s operator report](https://github.com/aurora-silicon/alarm-aurora/pull/631#issuecomment-7601881919) · [Exact package CI](https://github.com/aurora-silicon/alarm-aurora/actions/runs/48650434506)

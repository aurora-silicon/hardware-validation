# J614s protected playback for Speakerguardd #386

The contributor tested J614s with Speakerguardd v2 runtime
`b9a33b4ca07fc2826ba737204ab1c40de4399ef9`. On that runtime, the
contributor reported a passing 420-second protected playback and
supervisor failover test. The test recorded 39,779 samples with zero
lost records, zero amplifier faults and zero kernel audio, TDM or DART
errors. Protection returned after the supervisor restarted, and ended
cleanly when playback became idle.

PR head `3f5d3da3122194f4c021d8edaad5e8d0c7e71ca2` is one commit
ahead of the tested runtime. Its sole change is the qualification entry
in `packaging/session/gate.json`. The hardware report covers one J614s
and the parent runtime. The automatic migration scope is tracked in the
PR review.

[Contributor's hardware report](https://github.com/aurora-silicon/speakerguardd/pull/386)

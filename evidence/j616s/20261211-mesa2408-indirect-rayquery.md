# J616s Mesa #2408 indirect RayQuery

J616s on kernel `7.3.0-m4.273` compared Mesa `4685baea461cf76428047bc6e9f8bbfa29b110b0` with base `1cffecb82c9e`. Five targeted RayQuery cases passed on the candidate, compared with one pass on base. The compute RayQuery CTS returned 494 passes and 236 unsupported cases on both arms. The compute list returned 4,237 passes on both arms. The contributor saw zero GPU recoveries.

The application run used an integration branch carrying other changes.

[Contributor hardware and CTS results](https://github.com/aurora-silicon/mesa/pull/2408)

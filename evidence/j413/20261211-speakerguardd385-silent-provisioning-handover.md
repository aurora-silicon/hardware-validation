# J413 silent provisioning and seat handover for speakerguardd #385

The contributor reports a silent speaker-protection check on a J413 M2 MacBook Air running Fedora 45, kernel `876e1144deec` and exact speakerguardd candidate `4889d0145a37c8e785c149ea81ffdd67b63c8a8b`.

The check covered two logins and two logouts started concurrently with full provisioning, plus one ordinary login and logout. The contributor reports that the active seat0 user had the speaker graph and protection ready each time, with zero protection trips and zero SELinux AVCs.

[J413 result](https://github.com/aurora-silicon/speakerguardd/pull/385#issuecomment-7602316154) · [Test details](https://github.com/aurora-silicon/speakerguardd/pull/385)

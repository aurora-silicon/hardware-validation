# J815 Centauri wake trigger configuration

The [Linux #4873 contributor report](https://github.com/aurora-silicon/linux/pull/4873) describes checks on a 15-inch M5 MacBook Air on 2026-12-08 using combined kernels. The contributor repeated the check after a cold boot.

The wireless device advertised both the any-activity and disconnect triggers. Each could be enabled individually and disabled. The wireless configuration layer rejected enabling both at once. The report lists no new N1 kernel warnings, kernel faults or failed system services.

No armed system sleep followed by a Wi-Fi wake was demonstrated. Wake filtering, disconnect handling and wake-reason delivery remain unverified. The combined kernel commit and Aura and stub versions were unspecified. This evidence does not establish a result at the current PR revision or change the board's Wi-Fi rating.

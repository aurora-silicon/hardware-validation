# J316s Stage 2 fixtures on 2026-12-12

J316s (M1 Pro, T6000) passed both native suites at [61ffd6dd0bed1157f2c45c51d1126d6f0a2b9981](https://github.com/aurora-silicon/nixos-aurora/commit/61ffd6dd0bed1157f2c45c51d1126d6f0a2b9981). This revision isolates the CLI from the host measurement after the [earlier J473 failure](../j473/20261212-nixos-478-stage2-fixtures.md).

| Command | Passed | Time |
| --- | ---: | ---: |
| `python3 -B -I stage2/test_nixos_stage2.py -v` | 45/45 | 0.258 s |
| `python3 -B -I stage2/test_bootchain.py -v` | 181/181 | 3.550 s |

The adapter checks cover the intended refusal, the hold when a different image is loaded, both spent-image diagnostics and comparisons of the fixture ESP contents.

[The lab report](https://github.com/aurora-silicon/nixos-aurora/pull/478#issuecomment-7644396269) records Aurora Fedora Remix 45, kernel `7.3.0-8b06c2bae9f9-48687699427.1-aurora-edge`, Stage 2 `dev-b93a92cf49ae`, U-Boot `2026.07-g5c0d5fe1a222` and Python 3.15.2. Both suites used temporary files in RAM. The boot ID stayed constant, SELinux remained enforcing and the failed unit count stayed at zero. No kernel errors or AVC denials appeared during the run. The tester removed the temporary tree.

These results cover the Python updater with fixtures. Installing, booting and committing a trial on a live NixOS system remain untested at this revision.

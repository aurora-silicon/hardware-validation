# J473 Stage 2 adapter test failure on 2026-12-12

On J473 (M2, T8112), 44 of 45 NixOS adapter tests passed at [e1da37a1828a0f4bd2e9f68250d132a59a70a707](https://github.com/aurora-silicon/nixos-aurora/commit/e1da37a1828a0f4bd2e9f68250d132a59a70a707). The Mac ran Aurora Fedora Remix 45, kernel `7.3.0-a83e69cc592b-48509991698.1-aurora-edge`, Stage 2 `dev-b93a92cf49ae`, U-Boot `2026.07-g5c0d5fe1a222` and Python 3.15.2.

`test_main_reports_a_refusal_and_keeps_the_esp` returned 0 where the fixture expected 1. The CLI saw the running Mac’s Stage 1 measurement and held the update before reaching the intended device tree compatibility check. The test run stopped after the adapter suite and the temporary tree was removed.

[The lab report](https://github.com/aurora-silicon/nixos-aurora/pull/478#issuecomment-7644396269) identifies a fixture isolation problem. [The corrected suite ran on J316s](../j316s/20261212-nixos-478-stage2-fixtures.md). A J473 rerun at the corrected revision and a live NixOS boot remain unverified here.

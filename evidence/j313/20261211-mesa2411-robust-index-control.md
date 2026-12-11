# J313 robust-index control for Mesa #2411

The contributor compared exact Mesa `9f6e87afccef7333f8706470da94585b4c94d852` with base `52291dab8c8c34355cad51e2b09142f56dc0a58d` on one J313 G13G boot. Both release builds ran with disabled shader caching. The 25,898-case robustness and draw CTS comparison matched on every case, with 25,071 passes, 827 unsupported and zero failures or pipeline refusals in each arm. The contributor reported zero GPU faults or recoveries.

This control covers the shared draw code on the earlier GPU family. The focused scratch-path measurement used J813.

[J313 and J813 hardware report](https://github.com/aurora-silicon/mesa/pull/2411#issuecomment-7612509390)

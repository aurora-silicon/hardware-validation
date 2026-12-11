# J813 robust-index scratch comparison for Mesa #2411

The contributor compared exact Mesa `9f6e87afccef7333f8706470da94585b4c94d852` with base `52291dab8c8c34355cad51e2b09142f56dc0a58d` on one J813 G17G boot using release builds and disabled shader caching. Outcomes matched on all 78,434 robustness and draw CTS cases, with 67,659 passes, 10,775 unsupported and zero failures or pipeline refusals on each arm.

The targeted unaligned 16-bit indirect indexed draws matched all 256 expected pixels both in and out of bounds. The robust-index function ran twice on each arm. Geometry heap calls fell from two to zero when the candidate used per-command-buffer scratch. The contributor reported zero GPU faults or recoveries.

[J813 and J313 hardware report](https://github.com/aurora-silicon/mesa/pull/2411#issuecomment-7612509390)

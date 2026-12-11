# Mesa #2445 spilled MSAA clears and layer selection on J873g

The contributor tested exact Mesa `34d377803ce6d9657a7d3f902bb5ba9ef029f789` on J873g (T8152, G18G B1) using `7.3.0-aurora-j873-g18lmsaa+` with Linux #5656's bit 55 enabled. Across 4,050 layered multisample-resolve cases against Mesa `9936f4a7f123`, passes increased from 2,970 to 3,168. The 198 additional passes covered RGBA32 float, signed-int and unsigned-int 2x/4x layered spilling. The contributor reported zero failures, regressions and GPU faults. [Contributor hardware report](https://github.com/aurora-silicon/mesa/pull/2445)

The non-layered RGBA32 multisample-resolve control passed 174 of 288 cases without failures or GPU faults. The native Asahi suite passed 289 tests with one skip.

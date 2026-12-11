# J873g retest of Mesa #2456 after restoring M5 eligibility

The author tested Mesa `a364d6c4ad828f4692f2c3eed79cabc15098f0b1` on J873g (G18G B1) with kernel release `7.3.0-aurora-j873-ave+`. The deferred-clear fixture passed. Dynamic-rendering CTS passed 240/240 cases, and the selected depth/stencil clear family passed 210/305. The author reported zero failures or GPU faults.

At 1920×1080, the whole-image clear plus draw took 93.57 ms and the empty clear pass plus draw took 91.43 ms, with pixel and depth readback verified. [Author retest](https://github.com/aurora-silicon/mesa/pull/2456#issuecomment-7629601941)

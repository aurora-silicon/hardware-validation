# J873g CPU energy-aware scheduling with Linux #5694

The author tested Linux `eefd370e0182dd9b5ea290edaa569572f722bb3b` on J873g (T8152) with kernel release `7.3.0-aurora-j873-em+`. Three energy-model domains registered, with 7/7 efficiency-core, 20/20 middle-core and 20/20 performance-core operating points. The author reported zero inefficient operating points and energy-aware scheduling enabled with the schedutil governor.

The author reported 146/150 light-task wakeups on efficiency cores, 170/172 heavy single-thread samples on a performance core and zero errors. This is the reported J873g candidate result. [Author measurements](https://github.com/aurora-silicon/linux/pull/5694)

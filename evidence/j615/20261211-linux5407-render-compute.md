# Linux #5407 render and compute scheduling on J615

On J615 (M3, T8122), the owner reports that serializing a VM's render and compute work at `d011a4c692752531be84e4f81acd7a2aca2d90fd` prevented device loss in the 400 ms dispatch and full-mix controls. Render completion waited up to 8.5 s and 7.3 s respectively. The 25 ms case dropped from 5,648 and 5,512 iterations on the installed control to 1,439 and 1,664 on the serialized trial. The ray-query full mix stalled in both arms.

The owner later reports that admitting up to eight renders per turn kept the 8.5 s wait, one compute pipe per VM still lost the device after four completions, and deferring renders only after 40 ms preserved short-dispatch throughput but still lost the device with 400 ms dispatches. The report does not provide exact revisions for those three variants. The owner reported the saved kernel restored and the lease released after the later rows.

[Serialized trial and baseline](https://github.com/aurora-silicon/linux/issues/5407#issuecomment-7596722589) · [Three variant results](https://github.com/aurora-silicon/linux/issues/5407#issuecomment-7598985063)

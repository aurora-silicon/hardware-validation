# J274 Mesa #2451 geometry-shader ray queries

The author reports running Mesa `5f007108d6e5f519271ddbbfa4933f22ab187f26` on J274 (Apple M1, T8103, G13G) with kernel `7.3.0-j274-sleep+`. The mutable-descriptor geometry-shader subset rose from 0/30 passes at baseline `ba98b1b5170` to 30/30 passes.

The author also reports 180/360 passes in the broader mutable-descriptor acceleration-structure group, 9/12 in the geometry descriptor-buffer group, and 247/496 in the geometry-shader ray-query group. The run reported zero failures or GPU faults. [Author measurements and scope](https://github.com/aurora-silicon/mesa/pull/2451)

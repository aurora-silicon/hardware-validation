# J274 Mesa #2453 AGX2 fragment exports

The author tested Mesa `d3760dbd337d398f5b29237b9140911c31807029` on J274 (T8103, G13G) with kernel release `7.3.0-j274-sleep+`. Graphics float-control CTS passes increased from 4,007/5,000 on Mesa `ba98b1b5170` to 4,202/5,000. The compute float-control group passed 2,134/2,569. The author reported zero failures, warnings or GPU faults on the candidate. [Author measurements](https://github.com/aurora-silicon/mesa/pull/2453)

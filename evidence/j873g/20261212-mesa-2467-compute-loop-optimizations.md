# Mesa #2467 compute loop optimizations on J873g

The author tested exact Mesa `cec10340e31f3492df77a64e0fccf68dd038ca02` on J873g (M6, G18G B1). Four alternating A/B rounds per workload produced bit-identical output. The nested loop fell from 5.828 to 1.878 ms, the byte lookup-table workload from 1.869 to 1.610 ms, and the loop-invariant special-function workload from 1.476 to 1.417 ms. The nested loop also matched bit for bit at 13×13 and 3×5 iterations.

The selected Vulkan CTS groups reported 1,063 passes with zero failures or GPU faults, covering basic compute pipelines, loops, selection operators and SSBO layouts. [Author validation](https://github.com/aurora-silicon/mesa/pull/2467)

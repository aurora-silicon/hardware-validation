# Mesa #2458 render-pass continuation and subset merging on J873g

The author tested Mesa `7e0da26709fe8cf2478232150997e161680ede9f` on J873g (M6, G18G B1). Vulkan CTS reported 7,814 passes, zero failures and zero GPU faults. The author also reported 291 unit passes with one skip. [Author validation](https://github.com/aurora-silicon/mesa/pull/2458)

The alternating A/B reported elapsed-time reductions of 82.8% for eight-pass merging, 37.0% for subset merging and 77.1% for 4× MSAA merging. The A/B output matched bit for bit.

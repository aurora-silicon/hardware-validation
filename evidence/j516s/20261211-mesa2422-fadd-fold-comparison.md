# J516s FP16 CTS comparison for Mesa #2422

J516s G15S compared exact Mesa `4587143d6ea953401136281de17368db97c2b823` with base `83742aa825b261ea7cdef8477345a4a155f9dc75` on the stock Asahi kernel. The lab disabled Mesa shader caching. All 312 Vulkan CTS cases passed on both arms with identical outcomes, zero pipeline refusals and zero new GPU fault or recovery messages.

The cases covered FP16 addition and subtraction, conversion and float controls. Both arms exposed the same 192 Vulkan extensions and 301 enabled features. This comparison measured CTS parity, with fold activation left unmeasured.

[Exact J516s hardware report](https://github.com/aurora-silicon/mesa/pull/2422#issuecomment-7612822388) · [J713 control](../j713/20261211-mesa2422-fadd-fold-comparison.md)

# Mesa #2457 covered-draw load and store elision on J873g

The author tested Mesa `4d0b14903a06359d2540492a319fd97df1e40de4` on J873g (M6, G18G B1). Vulkan CTS reported 566 passes, zero failures and zero GPU faults. The author also reported 377 unit passes with one skip. [Author validation](https://github.com/aurora-silicon/mesa/pull/2457)

Covered-draw and untouched-attachment timing fell by 35.1% in the alternating A/B. The A/B output matched bit for bit.

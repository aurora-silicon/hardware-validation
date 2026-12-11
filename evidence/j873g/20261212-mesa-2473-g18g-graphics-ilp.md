# Mesa #2473 graphics load scheduling and SFU latency on J873g

The contributor built assertion-enabled and release Mesa at exact `a3f3293e7324856cfc1d7130376caaea6c6776a2` on Mac mini M6 J873g (T8152, G18G B1, firmware 26B123). The assertion-enabled compiler suite passed 2,479 tests. Borealis Vulkan CTS passed 464 cases with no failures or GPU faults.

The contributor ran two rounds of 11 draws per arm, with the shader cache disabled and bit-exact pixel hashes. Fragment device-load workloads improved by 16.0–33.2%, and the vertex skinning test improved by 1.6%. The reported 4-tap fragment texture loop and PBR controls showed no regression. In a separate experimental arm, enabling fragment-loop sample hoisting slowed the 4-tap loop by 3.9% and raised register use from 71 to 95 GPRs. The tested head keeps that hoisting disabled. [Contributor results](https://github.com/aurora-silicon/mesa/pull/2473)

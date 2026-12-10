# Linux #5558 dock-lit deep sleep on J773g

The contributor compared two debug kernels based on main `7a5c46f5` on J773g (M4 Mac mini) with a dock-connected RTX 5070 eGPU. The baseline `7.3.0-j773g-as5f` hung on cycle four with an asynchronous SError during resume. The candidate `7.3.0-j773g-as5g` with both PR commits completed all 20 cycles without an SError or hang.

The contributor reports that the candidate's three modified files match PR head `c61197fad64e6575dae70e3fe9b465d0bbf8a3f0` byte for byte. The debug kernel used a separate integration tree. The added system-sleep guard counted zero held framebuffer damage operations. A boot of the current PR head and a separate test of the first commit are still open.

[Contributor record and qualification scope](https://github.com/aurora-silicon/linux/pull/5558)

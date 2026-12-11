# J700 GPU soak for Linux #5026

The contributor ran Linux `225b9bfa6a028c6eea898aff81fe7daf4d9c00bb` on J700 (MacBook Neo) on AC with firmware 26.6.2. The 20-minute gpubench soak included the 30-test suite and repeated render, compute, concurrent and idle/wake cases.

All 450 runs completed without failure. Every checked CRC matched, and the contributor reported zero GPU faults, warnings or oopses. The machine returned to its saved boot. Firmware 26.6.2 leaves the new SRAM voltage input path inactive, so this result covers regression testing on the installed firmware. J700 on firmware 27.2 remains open.

[J700 contributor report](https://github.com/aurora-silicon/linux/pull/5026#issuecomment-7605452382)

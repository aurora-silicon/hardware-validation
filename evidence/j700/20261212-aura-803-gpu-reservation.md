# J700 GPU memory reservation on firmware 27.2

On the MacBook Neo (J700), the [Aura #803 trial](https://github.com/aurora-silicon/aura/pull/803) combined `f7630cd430756b6130804d23cda780c2d5c1b368` with [Aura #800](https://github.com/aurora-silicon/aura/pull/800). Linux `e5ba1cbb1dd99e562e45c1c07f7d7a06c4613ece` identified Stage 2 as `1.0.0b20-143-gf7630cd4-dirty`. The owner reported a 1,568 KiB GPU firmware data reservation, SELinux enforcing and zero failed units.

Linux identified the GPU firmware and reported the graph ready at 1.956976 seconds. Preparation then failed with EIO and the GPU probe returned -5. The display coprocessor had already crashed at 1.357606 seconds, followed by display bind error -19. The trial verifies the reservation in this combined build. GPU acceleration and stable display operation remain open.

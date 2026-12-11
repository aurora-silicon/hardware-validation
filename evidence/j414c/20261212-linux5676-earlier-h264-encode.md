# J414c H.264 encode in the earlier Linux #5676 trial

The author tested an AVE driver module from revision `c9d8aef79a66` on a J414c M2 Max with the dock05 kernel `5b79c388`. A temporary device tree overlay enabled the encoder. FFmpeg used the V4L2 H.264 encoder with NV12 input and Annex B output at 1600×1200. [Author hardware report](https://github.com/aurora-silicon/linux/pull/5676)

- Two independent open, encode and close cycles each produced 300 of 300 software-decoded frames. The encoded bytes matched across both cycles. Mean PSNR was 41.64 dB against the changing input.
- One engine encoded 7,200 frames in 76.29 seconds, or 94.38 fps. The separate trial paced at 60 fps produced 3,600 of 3,600 decoded frames at 9.24 Mbit/s.
- The author reported no encoder IOMMU faults, firmware timeouts or reset failures. Runtime power management returned the device to suspended.

The live result applies to the earlier module and temporary overlay. The draft still lists a hardware repeat at the revised head and a whole-kernel boot as pending.

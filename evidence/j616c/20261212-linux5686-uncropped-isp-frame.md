# J616c Linux #5686 uncropped ISP frame

The author reports that their local `7.3.0-j616c-nixos` kernel exposed 3040×2880 after the existing V4L2 presets on J616c with the IMX958 sensor and 27.2 stub. Zero-copy DMA-BUF capture and Borealis Vulkan dewarp ran with zero ISP or DART errors.

The author used an equivalent local patch. Exact PR head `ba69d4b33599e2f18f056339ee7fd4d67facf1d3` still awaits its own native boot. [Author measurements](https://github.com/aurora-silicon/linux/pull/5686)

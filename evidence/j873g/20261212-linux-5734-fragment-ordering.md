# J873g G18 fragment ordering capabilities

The contributor ran a guarded one-shot boot on J873g (Mac mini M6, G18G B1) with exact Linux `9250fb9c77149ecaace9066a1c058171272da67a`. The DRM GET_PARAMS feature mask reported fragment barriers, ordered fragment barriers and ordered partial renders (bits 14, 44 and 45). [Author hardware report](https://github.com/aurora-silicon/linux/pull/5734)

Borealis Vulkan CTS with the shader cache disabled passed eight API smoke, twelve synchronization smoke and three binary semaphore cases. Four cases were unsupported. The contributor reported zero failures, GPU faults or refusals, removed the trial files and verified the saved default kernel after the run. A full multi-pass render-pass CTS sweep remains pending.

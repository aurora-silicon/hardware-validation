# Mesa #2466 vector word-load merging on J873g

The author tested exact Mesa `b0dcc5f213cc36d8cf0586967b889d77045fb9aa` on J873g (M6, G18G B1). Fragment readback hashes matched exactly for pipelines using robust buffer access, storage buffers and buffer device addresses.

The selected Vulkan CTS groups reported 1,295 passes with zero failures or GPU faults, covering fragment buffer robustness, SSBO and UBO layouts, and API smoke. [Author validation](https://github.com/aurora-silicon/mesa/pull/2466)

# Mesa #2424 G18G storage-image descriptor bounds on J873g

The author tested Mesa head `b6c06f21f478d709bc3f3f65655045d0dca54aaa`
against `9ec27cb56d15` on the Mac mini M6 (`J873g`, `G18G B1`) using a
Borealis release build with assertions disabled. The Vulkan CTS sample
covered 1,184 cases across mutable-descriptor compute and image stores.

| Build | Pass | Fail | Unsupported |
| --- | ---: | ---: | ---: |
| Baseline | 846 | 120 | 218 |
| Candidate | 966 | 0 | 218 |

The author reported 120 fail-to-pass changes, zero pass-to-fail changes,
zero stderr refusals and zero GPU faults. The `agx3_graphics_compile` suite
passed 1/1 on J873g, including `test_g18g_storage_images_entry_limit`.

[Author test report](https://github.com/aurora-silicon/mesa/pull/2424) ·
[Exact hosted Build and test](https://github.com/aurora-silicon/mesa/actions/runs/48742001768)

# J873g cumulative signal and barrier trial

The [Linux #5728 contributor report](https://github.com/aurora-silicon/linux/pull/5728#issuecomment-7640961204) covers a one-shot boot of `7eed3d205d42c541a760b7562dee12dfe90d421b` on a Mac mini M6 (J873g, T8152, G18G B1). The reported GET_PARAMS feature mask `0x01f139a1e0085c03` includes exact prior barriers (12), fragment barriers (14), cumulative signals (29), ordered fragment barriers (44) and ordered partial renders (45).

The contributor used an assertion-enabled Borealis build with shader caching disabled.

| Vulkan CTS group | Passed | Unsupported |
| --- | ---: | ---: |
| API smoke | 8 | 0 |
| Synchronization smoke | 12 | 2 |
| Timeline semaphore one-to-n | 955 | 0 |
| Basic compute pipelines | 80 | 2 |
| Total | 1,055 | 4 |

The contributor reported zero failures and zero GPU faults, then restored the saved kernel. The report also records 142 passing G18 host tests. This trial covers G18G only. It does not repeat every contract check from the earlier head.

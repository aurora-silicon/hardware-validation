# J616s Mesa #2406 cooperative matrices

The contributor compared Mesa `1b51576c0bbaa87bf03bca615954d4561d130823` with `1cffecb82c9e` on J616s, kernel `7.3.0-m4.273`. The cooperative-matrix Vulkan CTS covered 51,717 cases and recorded zero failures. Twelve cases moved from Pass to NotSupported, which the contributor attributed to the CTS shared-memory limit. The robust-access probe passed 12/12. The reported prompt-processing score rose from 473.0 to 493.1 tokens/s.

The contributor also reported a D3D12 test moving from Skip to Fail, with a same-base rerun pending. The reported native run covered J616s.

[Contributor hardware and CTS results](https://github.com/aurora-silicon/mesa/pull/2406)

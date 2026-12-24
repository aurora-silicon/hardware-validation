# J616s saved-default boot attestation on 25 December 2026

**Partial.** Zero-reboot live remote SEP attestation passed on the **saved production default** installation (`7.3.0-89.fc45.aurora.aarch64` + Aura `1.0.0b23.1-1-g839d6986`), closing the saved-installation gap noted in the [18 December trial receipt](20261218-boot-attestation.md). Status remains `partial` because the saved default still boots in advisory mode (`policy=u-boot off, stage2 off, stage1 off`, `lockdown=[none]`, `sig_enforce=N`, `kexec_load_disabled=0`, no `/dev/tpm0`), without Apple `dcrt` key provenance or release-signed CoRIM admission. See [tracking issue #57](https://github.com/aurora-silicon/aurora-platform/issues/57).

## Saved-default boot environment

Collected read-only on `boot_id=6ffc95db-c090-4703-8cf3-0fe0beb0085f` with zero writes to the Mac and zero reboots. Both pre- and post-collection invariant checks confirmed `SELinux=Enforcing`, `0` failed systemd units, empty `next_entry`, and `/boot/efi/aura-try` absent.

| Property | Observed value |
|---|---|
| Kernel | `7.3.0-89.fc45.aurora.aarch64` (`97e6863748acd7516f61c81fd59a2125e1e99534`) |
| Stage 1 | `1.0.0b20-179-gb8c198bd` (`stage1_flavour=dev`) |
| Stage 2 | `1.0.0b23.1-1-g839d6986` (`aurora,sep-handoff` active) |
| SEP / TPM devices | `/dev/sep-attest`, `/dev/sep-bio`, `/dev/sep-bio-rearm`, `/dev/sep-key`, `/dev/sep-pnon`; no `/dev/tpm*` |
| Boot security record | `policy=u-boot off, stage2 off, stage1 off`, `state=unverified`, `advisory=1`, `uefi_secure_boot=off` |
| Runtime hardening | `lockdown=[none]`, `sig_enforce=N`, `kexec_load_disabled=0`, `32` DMA IOMMU groups |
| Touch ID | Restored 1 enrolled identity across reboot |

## Independent witnesses matched against `AURMBL01`

The 5-event sealed measured boot log (`dtb`, `kernel`, `prev-stage-0`, `stage1-info`, `secboot-policy`; slot flags `0x6`, locked) matched independent SHA-384 witnesses read directly from the Mac's installed kernel package and committed Stage 2 image:

| Component | Source on Mac | Size (B) | SHA-384 | Verdict |
|---|---|---:|---|---|
| `dtb` | `/usr/lib/modules/7.3.0-89.fc45.aurora.aarch64/dtb/apple/t6040-j616s.dtb` | 203,336 | `ec09dce73fc36c00c12d7974c4cdad081e442dc72d59fe3048c9d829c2f3e1c9003946dec64e8e6547b3853ce7333c52` | `6` (measured) |
| `kernel` (U-Boot) | `/boot/efi/m1n1/boot-ctxr.bin:gz0` (offset `4568288`) | 868,536 | `2dc08ec8d4b5be31098f6d3e8a97015567debdbbea2e4fc5a879cbe722fccc01825ee07a9f07c56e069c8a6b36e71469` | `6` (measured) |
| `prev-stage-0` | Stage 1 handoff record | — | `106ee4af3eeb80890f565c8a8081ecdb2b60daf25f9352d10a9e02e27d7c18a6404d10fd64dcff5b6974699747d54c7f` | `5` (unsigned) |
| `stage1-info` | Booted Stage 1 LocalPolicy COIH | — | `7adfd2aa12836b23a91c8ff2a6d5435671a0b975c416cff4b8ae9ee24e5f2dd263707f5d50cfc176381531c0b0c8d937` | `6` (measured) |
| `secboot-policy` | Stage 2 policy string | — | `571ad683ab897ef2f88688a80066a093418c003c57e222ec76a226f5149d40a0cbfd7fac38bb0ed6ecf20ca0dcc8b2a7` | `6` (measured) |

## Live remote challenge and negative controls

The buildbox generated fresh 32-byte and 16-byte random nonces, streamed `aurora-platform@66623cc` `attestation/aurora-attest-collect` (`dc58ce944a30f47d...`) over SSH stdin, and verified both quotes against the pinned 17 December J616s hardware DAK (continuity check across reboots and OS upgrades):

| Challenge | Elapsed | Chip / `AONSecurity` | DAK ECDSA | LocalPolicy TBPM | Sealed log & slot lock | `sep-csr/1` lab CoRIM | Negative controls refused |
|---|---:|---|---|---|---|---|---|
| Fresh 32 B | 1.234 s | `0x6040` / `0x800002f` | 4/4 PASS | Match | Match (`0x6`, locked) | PASS (`release_authorized=false`) | Wrong nonce, wrong DTB, wrong U-Boot, 1-bit outer sig, 1-bit MBL framing, 5/5 component SHA-384 flips |
| Fresh 16 B | 1.010 s | `0x6040` / `0x800002f` | 4/4 PASS | Match | Match (`0x6`, locked) | PASS (`release_authorized=false`) | Wrong nonce, wrong DTB, wrong U-Boot, 1-bit outer sig, 1-bit MBL framing, 5/5 component SHA-384 flips |

## Honest limits

- `kernel` in the Stage 2 `AURMBL01` log measures U-Boot, not the Linux kernel/initramfs/cmdline; the saved boot runs in advisory mode with UEFI Secure Boot and lockdown off.
- Key continuity is anchored to the lab-pinned J616s DAK (no Apple `dcrt` chain against an adversarial owner).
- No resident EL2 `TPM_GUEST` (`/dev/tpm0`), no P3 DMA isolation proof, and no production release-signed CoRIM.
- Lab receipt: `traces/boot/20261225-eac-saved-attest/j616s-saved-attest.json`.

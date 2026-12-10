# Saved J473 ProRes encode buffer geometry

On J473 (M2 Mac mini) with saved Linux `a83e69cc592b`, firmware 27.2 and Stage 2 `8d2191a4`, the same synthetic 640×360 input produced a 79,838-byte HQ frame through a stride-aware raw hardware helper and an 80,563-byte MOV through the installed FFmpeg hardware encoder. Independent decode-back of the two outputs returned the same frame hash. No scoped faults were recorded. The saved boot was verified and all aliases were released. An earlier J473 attempt stopped before the codec call because `v4l2-ctl` was unavailable.

On J616s saved 27.2, the board-sweep ProRes step produced zero bytes with a packed 460,800-byte fixture. The driver advertises 471,040 bytes on `876e1144deec`. The host-side input reader control rejected the smaller buffer and accepted one at the advertised size. The target probe did not retain its exit status or stderr. The subsequent [saved J616s retest](../j616s/20261211-edge-876e1144-fw272-saved-sweep.md) captured the short-read diagnostic and decoded a complete hardware-encoded frame with the padded fixture.

Lab evidence is retained under `traces/codec/20261211-j473-msi-handback.Ge0ztIei`. [ProRes encoding driver](https://github.com/aurora-silicon/linux/pull/3918)

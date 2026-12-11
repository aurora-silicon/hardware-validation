# J473 saved Firefox decoder identity

On saved Linux `a83e69cc592b`, J473 played three 4K Firefox clips with hardware video decode and WebRender. The operator observed 916 VA-API events. Both expected executable library mappings in the same decoder process matched the installed decoder and VA driver by inode, Btrfs mount device and SHA-256. The before and after saved-system checks matched, and the operator released the machine.

Both USB-C ports reported host role with six USB roots before and after the same-boot test. The attached drive's counters did not change, and the Thunderbolt interface received no bytes in the 33-second sample. A role-matched USB data-transfer check remains open. [Earlier USB root comparison](20261212-saved-usb-root-comparison.md)

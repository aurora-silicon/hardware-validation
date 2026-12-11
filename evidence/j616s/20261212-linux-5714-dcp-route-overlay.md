# Linux #5714 DCP route overlay on J616s

The author tested the `appledrm.ko` change from `f7e9c71ae7725918d52ed0244358c8c5f2c8d884` in a one-shot initramfs overlay on J616s. The saved kernel was `7.3.0-876e1144deec-48614616166.1-aurora-edge` and the reported OS firmware was 27.2. The loaded test module had build ID `b8f100f53115a1e0a24095a1a70d18d98f5d6dd0`.

All three expected DCP devices bound and four Type-C port entries enumerated. The internal panel stayed enabled with 18 modes around two s2idle cycles and one deep sleep. The author reported zero DCP crashes, flip/swap timeouts, kernel oops or failed units, and verified restoration of the saved kernel and stock module. [Author validation](https://github.com/aurora-silicon/linux/pull/5714)

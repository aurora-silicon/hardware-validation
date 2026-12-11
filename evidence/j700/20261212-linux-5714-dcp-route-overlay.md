# Linux #5714 DCP route overlay on J700

The author tested the `appledrm.ko` change from `f7e9c71ae7725918d52ed0244358c8c5f2c8d884` in a one-shot initramfs overlay on J700. The saved kernel was `7.3.0-864126f1e305-48356847381.1-aurora-edge`. The reported OS firmware was 26.6.2 and system firmware was 27.2. The loaded test module had build ID `722e6b1fa0c3a1736d5fa9cc4534a824a3585f11`.

Both expected DCP devices bound. Type-C ports 0 and 1 and the port 0 partner enumerated. The internal panel stayed enabled with seven modes around two s2idle cycles and one deep sleep. The author reported zero DCP crashes, flip/swap timeouts, kernel oops or failed units, and verified restoration of the saved kernel and stock module. Native OS firmware 27.2 remains a separate qualification. [Author validation](https://github.com/aurora-silicon/linux/pull/5714)

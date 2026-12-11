# K114s Aura #748 display handoff on the 27.2 stub

The operator tested Aura #748 at `361447e1bbd657bac3363e8254cd2a68e9be992d`, merged onto Aura main `d25b8154` for a guarded one-shot on the K114s M5 Pro. The Mac used its existing 27.2 stub (`26B8125)). The operator restored and verified the saved default.

The display handoff was published with zero handoff errors, and all five DCPs bound. The internal display was enabled at 3024×1986 with a lit backlight. The external display was enabled at 1920×1080. GDM and GNOME Shell ran, SELinux stayed Enforcing, and the report records zero failed units, AVC denials, oopses or DART faults. Boot log comparison with the saved default found the same or fewer DCP firmware messages. Native trials on the two new 27.2.1 stub paths remain pending. [Operator report](https://github.com/aurora-silicon/aura/pull/748#issuecomment-7627246187)

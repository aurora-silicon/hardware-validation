# Linux #4168 M4 Pro GPU regression control on J616s

The lab booted exact Linux `2fe3558de17d449e0c470df793e273f7ec2311ff` through a guarded one-shot on J616s with its matching DTB and the default kernel command line. The median of three OpenGL smoke runs was 23,260 versus 23,279 on saved Linux `876e1144deec`. Vulkan render and compute smoke produced valid CRCs, with 37,492 and 56,018 submissions respectively. No GPU or DART faults were reported.

The trial enumerated zero USB hosts versus two in the saved comparison. That observation needs its own matched USB trial to establish a cause. The lab verified return to the saved boot with no pending one-shot. [GPU and saved-return receipt](https://github.com/aurora-silicon/linux/pull/4168#issuecomment-7636836581)

# J616c Linux #5685 MCTF qualification

The author reports running the same qualification change on a J616c M4 Max with the 27.2 stub and their local `7.3.0-j616c-nixos` kernel. Both encoder instances registered a hardware MCTF device. The 1080p run measured 79.3 frames per second, 11.1 ms median processing time, and a 0.44 noise ratio, with zero AVE or DART errors.

The report scopes the native result to the author's local kernel. Exact Linux PR head `14c8b2b89666e3056affd3a8a1b3e425b8806ab8` still awaits its own native boot. [Author measurements](https://github.com/aurora-silicon/linux/pull/5685)

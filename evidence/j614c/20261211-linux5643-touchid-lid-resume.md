# J614c Touch ID after lid wake on Linux #5643

The author tested `4cdf08b1fa673af8bdd4d140629c40bd67d9e932` on a J614c M4 Max MacBook Pro (T6041). After a deep lid sleep and wake, fprintd retained the internal reader and the GNOME lock screen immediately offered fingerprint authentication. The author observed no failed services or new kernel errors. The report verifies reader availability after wake. [Author hardware report](https://github.com/aurora-silicon/linux/pull/5643)

On the paired baseline `180ab7a2042bdd2e0a3741845d58230972a659b1`, fprintd dropped the reader after both lid wakes when its device open returned busy. Restarting the service restored it until the next lid wake. The author also reports that earlier kernels before #2051 did not lose the reader across several lid wakes on the same machine.

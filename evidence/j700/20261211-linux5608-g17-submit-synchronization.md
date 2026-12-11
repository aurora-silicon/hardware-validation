# J700 G17 submit and synchronization checks for Linux #5608

J700 ran Linux head `a8614abecefd8289b313c072fddf4ecffad3aea0` against baseline `8b06c2bae9f99c98a0498b2aee2a6461c034f600`. Both arms used the same Vulkan libraries and CTS 1.4.7.1.

Both arms passed all 18,568 cases in the four-worker synchronization and smoke list and all five timeline semaphore reproductions. The head also passed eight API smoke and 131 command-buffer cases and finished a 600-frame Wayland cube run. The owner reported zero GPU faults, recoveries, firmware errors or new kernel errors. All system units were healthy. Four pre-existing session startup failures were present on both boots.

The board row covers the pre-merge head. The five changed files match the corresponding blobs in landed Linux `363ed100125920ef41eb47d452b0a125aa4a4389`.

[Exact-head J700 report](https://github.com/aurora-silicon/linux/pull/5608#issuecomment-7610237334) · [Linux landing](https://github.com/aurora-silicon/linux/commit/363ed100125920ef41eb47d452b0a125aa4a4389)

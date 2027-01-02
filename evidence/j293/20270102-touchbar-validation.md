
## aurora-diag suite input
```text
aurora-diag 0.6.0
aurora-diag suite  board=j293  (Apple MacBook Pro (13-inch, M1, 2020), apple,t8103)
kernel: 7.4.0-aurora29  mode: read-only  generated: 2027-01-02T10:56:49Z

[input] Input & Touch: PASS (3 pass, 0 warn, 2 skip, 0 fail, 0.00s)
  PASS  input.hid               kbd=Apple SPI Keyboard; trackpad=Apple SPI Trackpad; haptics=Apple SPI Trackpad Force Click
  PASS  input.kbd_backlight     kbd_backlight brightness=0/255 (read-only)
  SKIP  input.touchscreen       no touchscreen hardware in DT or input
  PASS  input.touchbar          Touch Bar bound (MacBookPro17,1 Touch Bar)
  SKIP  input.touchid_external  no external Magic Keyboard with Touch ID attached

Hardware-validation cells (j293)
  cell              status  hv_state  suite       summary
  input             PASS    working   input       kbd=Apple SPI Keyboard; trackpad=Apple SPI Trackpad; haptics=Apple SPI Trackpad Force Click
  kbd-backlight     PASS    working   input       kbd_backlight (0/255)
  touchscreen       NA      na        input       no touchscreen hardware
  touchbar          PASS    working   input       MacBookPro17,1 Touch Bar
  touchid-external  SKIP    untested  input       no external Magic Keyboard with Touch ID attached

RESULT: PASS (3 pass, 0 warn, 2 skip, 0 fail, 0.04s)
```

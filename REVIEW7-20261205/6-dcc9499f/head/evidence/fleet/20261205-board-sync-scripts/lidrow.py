#!/usr/bin/python3 -I
# lidrow.py: Touch ID lid row without hands. Creates a uinput SW_LID switch, closes then opens it,
# and asks fprintd for its readers at each step. Run as root under
#   systemd-inhibit --what=handle-lid-switch:sleep --mode=block
# so logind ignores the emulated lid. The uinput device is destroyed on exit.
import os, fcntl, struct, time, subprocess, sys
UI_SET_EVBIT, UI_SET_SWBIT = 0x40045564, 0x4004556d
UI_DEV_SETUP, UI_DEV_CREATE, UI_DEV_DESTROY = 0x405c5503, 0x5501, 0x5502
EV_SYN, EV_SW, SW_LID = 0, 5, 0
def devices():
    r = subprocess.run(["gdbus", "call", "--system", "-d", "net.reactivated.Fprint", "-o",
                        "/net/reactivated/Fprint/Manager", "-m", "net.reactivated.Fprint.Manager.GetDevices"],
                       capture_output=True, text=True, timeout=30)
    return (r.stdout or r.stderr).strip()
def log(*a): print(time.strftime("%H:%M:%S"), *a, flush=True)
log("before: fprintd GetDevices =", devices())
fd = os.open("/dev/uinput", os.O_WRONLY | os.O_NONBLOCK)
def emit(t, c, v): os.write(fd, struct.pack("qqHHi", 0, 0, t, c, v))
try:
    fcntl.ioctl(fd, UI_SET_EVBIT, EV_SW); fcntl.ioctl(fd, UI_SET_SWBIT, SW_LID)
    fcntl.ioctl(fd, UI_DEV_SETUP, struct.pack("HHHH80sI", 0x06, 0, 0, 1, b"board-sync emulated lid", 0))
    fcntl.ioctl(fd, UI_DEV_CREATE); time.sleep(2)
    log("emulated SW_LID device created (open)")
    log("open: GetDevices =", devices())
    emit(EV_SW, SW_LID, 1); emit(EV_SYN, 0, 0); t = time.time()
    log("lid CLOSED (SW_LID=1)")
    for i in range(10):
        time.sleep(1); d = devices()
        if "/Device/" not in d: break
    log("closed +%.1fs: GetDevices =" % (time.time() - t), d)
    time.sleep(3); log("closed +%.1fs: GetDevices =" % (time.time() - t), devices())
    emit(EV_SW, SW_LID, 0); emit(EV_SYN, 0, 0); t = time.time()
    log("lid OPENED (SW_LID=0)")
    for i in range(15):
        time.sleep(1); d = devices()
        if "/Device/" in d: break
    log("opened +%.1fs: GetDevices =" % (time.time() - t), d)
finally:
    emit(EV_SW, SW_LID, 0); emit(EV_SYN, 0, 0)
    fcntl.ioctl(fd, UI_DEV_DESTROY); os.close(fd)
    log("emulated device destroyed")
time.sleep(2); log("after: GetDevices =", devices())

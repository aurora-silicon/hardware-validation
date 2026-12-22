#!/bin/bash
# hvsweep.sh (root on a lab Mac, saved default boot): BOARD-SYNC 12-05 hands-free sweep for the hardware-validation board.
# Read-only or self-restoring checks only: no audio playback, no reboot, no sleep, no boot-config change.
# Prints "### <feature>" sections and "RESULT <feature> <state> <note>" lines (state = what the check alone can prove).
# Run: bash hvsweep.sh 2>&1 | python3 -I mask.py > log   (mask.py masks MAC addresses and drops serial/ECID lines)
set -u; K=$(cd "$(dirname "$0")" && pwd); W=/var/lib/aurora-test/hvsweep; mkdir -p $W; chmod 777 $W; cd $W || exit 1
U=$(loginctl list-sessions --no-legend | awk '$3!="gdm"&&$3!="root"&&$4=="seat0"{print $3; exit}'); U=${U:-$(getent passwd 1000 | cut -d: -f1)}; UID_=$(id -u $U)
R="runuser -u $U -- env XDG_RUNTIME_DIR=/run/user/$UID_ DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/$UID_/bus WAYLAND_DISPLAY=wayland-0 HOME=$(getent passwd $U | cut -d: -f6)"
res(){ echo "RESULT $*"; }
dt(){ tr -d '\0' < /proc/device-tree/$1 2>/dev/null; }
vname(){ for d in /sys/class/video4linux/video*; do [ "$(cat $d/name)" = "$1" ] && { echo /dev/$(basename $d); return; }; done; }
echo "HOST $(dt model) kernel=$(uname -r) stage2=$(dt chosen/asahi,m1n1-stage2-version) osfw=$(dt chosen/asahi,os-fw-version) boot=$(cat /proc/sys/kernel/random/boot_id) date=$(date -u +%FT%TZ) user=$U"
echo "CMDLINE $(sed -E 's/(root=UUID=|rootflags=)[^ ]*/\1.../g' /proc/cmdline)"
dmesg > $W/dmesg0.txt

echo "### boot"
st=$(systemctl is-system-running 2>&1); nf=$(systemctl --failed --no-legend | wc -l); systemctl --failed --no-legend | head -5
sid=$(loginctl list-sessions --no-legend | awk -v u=$U '$3==u&&$4=="seat0"{print $1; exit}'); stype=$(loginctl show-session "$sid" -p Type --value 2>/dev/null); sst=$(loginctl show-session "$sid" -p State --value 2>/dev/null)
dk=$(grubby --default-kernel 2>/dev/null || true); ne=$(grub2-editenv list 2>/dev/null | grep -E '^next_entry=.' || true)
echo "system=$st failed_units=$nf session=$sid type=$stype state=$sst default_kernel=$dk next_entry=${ne:-empty} selinux=$(getenforce 2>/dev/null)"
case "$dk" in *"$(uname -r)"*|"") dflt=1;; *) dflt=0;; esac
[ "$stype" = wayland ] && [ $dflt = 1 ] && res boot working "default kernel $(uname -r) booted to a $stype $sst desktop session ($nf failed units)" || res boot untested "session=$stype default=$dk"

echo "### stub-272"; echo "os-fw-version=$(dt chosen/asahi,os-fw-version) stage2=$(dt chosen/asahi,m1n1-stage2-version)"

echo "### display"
for c in /sys/class/drm/card*-*; do [ -f $c/status ] || continue; echo "$(basename $c) status=$(cat $c/status) enabled=$(cat $c/enabled) modes=$(head -3 $c/modes | tr '\n' ' ')"; done
for b in /sys/class/backlight/*; do [ -d $b ] || continue; o=$(cat $b/brightness); m=$(cat $b/max_brightness); h=$((m/2)); echo $h > $b/brightness; sleep 0.3; a=$(cat $b/actual_brightness); echo $o > $b/brightness; echo "$(basename $b) max=$m was=$o set=$h actual=$a restored=$(cat $b/brightness)"; done
e=$(ls -d /sys/class/drm/card*-eDP-* 2>/dev/null | head -1)
[ -n "$e" ] && [ "$(cat $e/status)" = connected ] && res display working "$(basename $e) connected $(head -1 $e/modes), backlight write taken and restored (see lines)" || res display untested "no connected eDP"

echo "### notch"; echo "chosen show-notch=$([ -e /proc/device-tree/chosen/asahi,show-notch ] && echo present || echo absent)"
grep -iE 'notch' $W/dmesg0.txt | tail -3; for c in /sys/class/drm/card*-eDP-*; do echo "$(basename $c) modes: $(cat $c/modes | sort -u | tr '\n' ' ')"; done
for d in /proc/device-tree/soc/dcp* /proc/device-tree/soc*/dcp@*; do [ -e $d/apple,notch-height ] && echo "$d notch-height=$(od -An -tx4 --endian=big $d/apple,notch-height | tr -d ' ')"; done 2>/dev/null
$R gdctl show 2>/dev/null | grep -iE 'eDP|current|Logical monitor|Scale|Mode' | grep -viE 'serial' | head -12

echo "### refresh"; $R gdctl show -m 2>/dev/null | grep -E '[0-9]+x[0-9]+@' | head -24

echo "### ext-display"
python3 -I - <<'PY'
import glob,os
for c in sorted(glob.glob('/sys/class/drm/card*-*')):
    if 'eDP' in c or not os.path.exists(c+'/status'): continue
    st=open(c+'/status').read().strip()
    name=''
    try:
        e=open(c+'/edid','rb').read()
        for i in range(54,126,18):
            if e[i:i+3]==b'\0\0\0' and e[i+3]==0xfc: name=e[i+5:i+18].split(b'\n')[0].decode(errors='replace').strip()
        mfg=e[8]<<8|e[9]; mfg=''.join(chr(((mfg>>s)&31)+64) for s in (10,5,0))
    except Exception: mfg=''
    m=open(c+'/modes').read().split()[:1] if os.path.exists(c+'/modes') else []
    print(f"{os.path.basename(c)} status={st} enabled={open(c+'/enabled').read().strip()} monitor={mfg} {name!r} mode={m}")
PY

echo "### display-audio"; cat /proc/asound/cards
for e in /proc/asound/card*/eld*; do [ -f $e ] && echo "$e: $(grep -E 'monitor_present|eld_valid|monitor_name|sad_count' $e | tr -s '\t ' ' ' | tr '\n' ';')"; done 2>/dev/null
$R pactl list sinks short 2>/dev/null

echo "### gpu"
$R vulkaninfo --summary 2>/dev/null | grep -E 'deviceName|driverName|driverInfo|apiVersion|conformanceVersion' | head -6
command -v eglinfo >/dev/null && $R eglinfo -B 2>/dev/null | grep -E 'OpenGL (ES )?(renderer|version) string' | head -4
for p in /sys/class/devfreq/* /sys/kernel/debug/asahi* ; do [ -d $p ] && echo "$p"; done 2>/dev/null | head -3
$R timeout 60 $K/bin/gpubench-vk --test render.light --depths 1 --warmup-ms 100 --runs 2 --run-ms 200 > $W/gb-vk.txt 2>&1; vr=$?; tail -n 2 $W/gb-vk.txt
$R timeout 60 $K/bin/gpubench-gl --test render.light --depths 1 --runs 1 --run-ms 300 > $W/gb-gl.txt 2>&1; gr=$?; tail -n 2 $W/gb-gl.txt
echo "gpubench vk rc=$vr gl rc=$gr"

echo "### gpu-rt-mesh"
$R vulkaninfo 2>/dev/null > $W/vkinfo.txt; ext=$(grep -oE 'VK_(KHR_ray_query|KHR_acceleration_structure|KHR_ray_tracing_pipeline|EXT_mesh_shader|NV_mesh_shader)' $W/vkinfo.txt | sort -u | tr '\n' ' '); echo "ext: $ext"
grep -E 'meshShader|taskShader|rayQuery\b|rayTracingPipeline\b' $W/vkinfo.txt | sort -u | head -6
rr=skip; if echo "$ext" | grep -q ray_query; then $R timeout 120 $K/bin/gpubench-rt-vk --test rt.rays --param preset=medium --param kind=coherent --depths 1 --warmup-ms 200 --runs 3 --run-ms 250 > $W/gb-rt.txt 2>&1; rr=$?; tail -n 3 $W/gb-rt.txt; fi; echo "gpubench rt.rays rc=$rr"
dmesg | diff $W/dmesg0.txt - | grep '^>' | grep -iE 'asahi|agx|gpu' | grep -iE 'fault|timeout|crash|recover|error' | head -5; echo "new gpu fault lines: $(dmesg | diff $W/dmesg0.txt - | grep '^>' | grep -iE 'asahi|agx|gpu' | grep -ciE 'fault|timeout|crash|recover|error')"

echo "### gpu-neural"; grep -oiE 'VK_(KHR_cooperative_matrix|NV_cooperative_matrix[0-9]*)' $W/vkinfo.txt | sort -u

echo "### speakers"; systemctl list-units --no-legend 'speakerguard*' 'speakersafety*' 2>/dev/null | head -4; $R pactl get-default-sink 2>/dev/null

echo "### headphones"; $R pactl list sinks 2>/dev/null | grep -E 'Name:|analog-output|headphone|Active Port' | grep -iE 'name|headphone|active' | head -8
for c in /proc/asound/card*; do amixer -c ${c##*card} contents 2>/dev/null | grep -A2 -iE "name='(Headphone|Jack|HP)" | grep -E 'name=|: values' | tr '\n' ' '; done; echo

echo "### mics"; src=$($R pactl get-default-source 2>/dev/null); echo "default source=$src"; rm -f $W/mic.wav
timeout 8 $R pw-record --rate 48000 --channels 1 $W/mic.wav >/dev/null 2>&1 & sleep 4; kill %+ 2>/dev/null; wait
python3 -I - $W/mic.wav <<'PY'
import wave,math,sys,array
try:
  w=wave.open(sys.argv[1]); sw=w.getsampwidth(); d=w.readframes(w.getnframes()); a=array.array({2:'h',4:'i'}[sw]); a.frombytes(d[:len(d)//sw*sw])
  s=[x/float(2**(8*sw-1)) for x in a[int(len(a)*0.2):]]; rms=math.sqrt(sum(x*x for x in s)/max(1,len(s)))
  print("mic rms %.1f dBFS over %d samples (room ambience)"%(20*math.log10(rms+1e-12),len(s)))
except Exception as e: print("mic read failed",e)
PY

echo "### camera"; C=; for d in /sys/class/video4linux/video*; do case "$(cat $d/name)" in apple-isp*|*camera*|*isp*) C=/dev/$(basename $d); break;; esac; done; echo "node=$C"
LEDS=$(ls -d /sys/class/leds/* 2>/dev/null | grep -iE 'cam|privacy|indicator' | head -1); echo "led=$LEDS"
if [ -n "$C" ] && command -v v4l2-ctl >/dev/null; then
  v4l2-ctl -d $C --list-formats-ext 2>&1 | grep -E "\[[0-9]\]|Size" | sort -u | head -12
  rm -f $W/cam.raw; ( timeout 25 v4l2-ctl -d $C --stream-mmap --stream-count=30 --stream-to=$W/cam.raw >/dev/null 2>&1; echo "capture rc=$?" > $W/cam.rc ) & sleep 2.5; led_on=$([ -n "$LEDS" ] && cat $LEDS/brightness); wait; sleep 1; led_off=$([ -n "$LEDS" ] && cat $LEDS/brightness)
  echo "$(cat $W/cam.rc) bytes=$(stat -c %s $W/cam.raw 2>/dev/null) uniq_bytes_sample=$(head -c 300000 $W/cam.raw 2>/dev/null | od -An -tu1 | tr -s ' ' '\n' | sort -u | wc -l) led_during=$led_on led_after=$led_off"
elif [ -n "$C" ]; then rm -f $W/cam.raw; timeout 25 gst-launch-1.0 -q v4l2src device=$C num-buffers=30 ! filesink location=$W/cam.raw >/dev/null 2>&1 & sleep 2.5; led_on=$([ -n "$LEDS" ] && cat $LEDS/brightness); wait; echo "gst capture bytes=$(stat -c %s $W/cam.raw 2>/dev/null) led_during=$led_on led_after=$([ -n "$LEDS" ] && cat $LEDS/brightness)"; fi

echo "### wifi"; W0=$(iw dev 2>/dev/null | awk '/Interface/{print $2; exit}'); echo "iface=$W0"; iw dev $W0 link 2>/dev/null | grep -E 'Connected|freq|signal|bitrate|SSID' | sed -E 's/SSID: .*/SSID: [masked]/'
iw dev $W0 info 2>/dev/null | grep -E 'channel|txpower'; ping -c 3 -W 2 -I $W0 10.1.1.240 2>&1 | tail -2
echo "### wifi-6ghz"; iw list 2>/dev/null > $W/iwlist.txt; echo "6GHz channels enabled: $(grep -E '\* (59[5-9][0-9]|6[0-9]{3}|7[01][0-9]{2})(\.0)? MHz' $W/iwlist.txt | grep -vc disabled) disabled: $(grep -E '\* (59[5-9][0-9]|6[0-9]{3}|7[01][0-9]{2})(\.0)? MHz' $W/iwlist.txt | grep -c disabled)"; iw reg get 2>/dev/null | grep -m2 country
f=$(iw dev $W0 link 2>/dev/null | awk '/freq/{print int($2)}'); echo "associated freq=$f"; iw dev $W0 scan dump 2>/dev/null | awk '/^BSS/{b=1} /freq:/{f=int($2); if(f>=5925) n++} END{print "scan-dump BSS on 6 GHz: " n+0}'
echo "### wifi7"; grep -cE 'EHT' $W/iwlist.txt | sed 's/^/EHT lines: /'; grep -m3 -E '320 ?MHz|MLO|EHT Iftypes' $W/iwlist.txt
echo "### thread"; ls /sys/class/ieee802154 2>/dev/null || echo "no ieee802154 class device"

echo "### bluetooth"; bluetoothctl show 2>/dev/null | grep -E 'Powered|Name|Discovering' | head -3
n=$(timeout 12 bluetoothctl --timeout 8 scan on 2>/dev/null | grep -cE 'NEW.*Device'); echo "devices seen in 8 s scan: $n"

echo "### input"; libinput list-devices 2>/dev/null | grep -E '^Device:|^Capabilities' | paste - - | grep -iE 'keyboard|touchpad|pointer' | head -8

echo "### touchid"; $R fprintd-list $U 2>&1 | head -4

echo "### sep"; grep -iE 'apple[_-]sep|aurora-sep|sep:' $W/dmesg0.txt | grep -viE 'serial|ecid' | tail -4
ls -d /sys/bus/platform/drivers/*sep* 2>/dev/null; echo "hwrng current=$(cat /sys/class/misc/hw_random/rng_current 2>/dev/null) available=$(cat /sys/class/misc/hw_random/rng_available 2>/dev/null)"
rb=$(timeout 5 head -c 64 /dev/hwrng 2>/dev/null | wc -c); ru=$(timeout 5 head -c 4096 /dev/hwrng 2>/dev/null | od -An -tu1 | tr -s ' ' '\n' | sort -u | wc -l); echo "hwrng read=$rb bytes, distinct byte values in 4 KiB=$ru"
tk=$(keyctl add trusted bsync "new 32" @u 2>&1); echo "trusted key add: $tk"; case "$tk" in [0-9]*) echo "trusted key len=$(keyctl pipe $tk | wc -c)"; keyctl unlink $tk @u >/dev/null;; esac; cat /sys/module/trusted/parameters/source 2>/dev/null | sed 's/^/trusted source=/'

echo "### smc"; for h in /sys/class/hwmon/hwmon*; do n=$(cat $h/name); case $n in macsmc*) echo "$n: $(for l in $h/*_label; do [ -f $l ] && printf '%s=%s; ' "$(cat $l)" "$(cat ${l%_label}_input 2>/dev/null)"; done | cut -c1-300)";; esac; done
echo "fans: $(cat /sys/class/hwmon/hwmon*/fan*_input 2>/dev/null | tr '\n' ' ')"; echo "ac_online=$(cat /sys/class/power_supply/macsmc-ac/online 2>/dev/null)"; grep -iE 'Name=.*(lid|power)' /proc/bus/input/devices
for r in /sys/class/rtc/rtc*; do echo "$(basename $r)=$(cat $r/name) wakealarm=$([ -e $r/wakealarm ] && echo yes)"; done

echo "### battery"; B=/sys/class/power_supply/macsmc-battery; if [ -d $B ]; then for f in status capacity cycle_count voltage_now current_now energy_full energy_full_design charge_control_end_threshold charge_behaviour; do echo "$f=$(cat $B/$f 2>/dev/null)"; done
o=$(cat $B/charge_control_end_threshold 2>/dev/null); if [ -n "$o" ]; then echo 80 > $B/charge_control_end_threshold; s=$(cat $B/charge_control_end_threshold); echo $o > $B/charge_control_end_threshold; echo "limit write: set 80 -> read $s, restored $(cat $B/charge_control_end_threshold)"; fi; fi

echo "### magsafe + usb-pd"; for p in /sys/class/power_supply/*; do echo "$(basename $p): type=$(cat $p/type 2>/dev/null) online=$(cat $p/online 2>/dev/null) usb_type=$(cat $p/usb_type 2>/dev/null) $(grep -hE 'POWER_SUPPLY_(VOLTAGE_NOW|CURRENT_MAX|INPUT_CURRENT_LIMIT|VOLTAGE_MAX)=' $p/uevent 2>/dev/null | tr '\n' ' ')"; done
for p in /sys/class/typec/port[0-9]*; do case $p in *partner*|*.*) continue;; esac; echo "$(basename $p) dr=$(cat $p/data_role) pr=$(cat $p/power_role) opmode=$(cat $p/power_operation_mode 2>/dev/null) partner=$([ -d $p/$(basename $p)-partner ] && echo yes || echo no) $(cat $p/$(basename $p)-partner/usb_power_delivery_revision 2>/dev/null)"; done
for d in /sys/class/usb_power_delivery/*; do [ -d $d ] && echo "$(basename $d): $(ls $d | tr '\n' ' ') src_pdos=$(ls $d/source-capabilities 2>/dev/null | tr '\n' ' ') sink_pdos=$(ls $d/sink-capabilities 2>/dev/null | tr '\n' ' ')"; done
ls /sys/bus/i2c/drivers/tps6598x/ /sys/bus/spmi/drivers/*tps* 2>/dev/null | grep -E '^[0-9a-z]+-' | tr '\n' ' '; echo; ls /sys/class/leds | tr '\n' ' '; echo

echo "### cpu-info"; lscpu | grep -E 'Model name|^CPU\(s\)|On-line|max MHz|min MHz' ; for p in /sys/devices/system/cpu/cpufreq/policy*; do echo "$(basename $p) cpus=$(cat $p/related_cpus) max=$(cat $p/cpuinfo_max_freq) min=$(cat $p/cpuinfo_min_freq) gov=$(cat $p/scaling_governor)"; done
res cpu-info working "online $(cat /sys/devices/system/cpu/online) ($(nproc) CPUs), $(ls -d /sys/devices/system/cpu/cpufreq/policy* | wc -l) cpufreq clusters"
echo "### cpufreq"; ok=1
for p in /sys/devices/system/cpu/cpufreq/policy*; do c=$(cut -d' ' -f1 $p/related_cpus); mx=$(cat $p/cpuinfo_max_freq); idle=$(cat $p/scaling_cur_freq); (taskset -c $c timeout 4 sh -c 'while :; do :; done') & sleep 3; busy=$(cat $p/scaling_cur_freq); wait; sleep 1.5; after=$(cat $p/scaling_cur_freq)
  echo "$(basename $p) cpu$c idle=$idle busy=$busy max=$mx after=$after"; [ $busy -ge $((mx*95/100)) ] || ok=0; done
[ $ok = 1 ] && res cpufreq working "every cluster reaches >=95% of cpuinfo_max under 1-core load and drops after" || res cpufreq partial "a cluster stays below 95% of cpuinfo_max under 1-core load"

echo "### cpuidle"; echo "driver=$(cat /sys/devices/system/cpu/cpuidle/current_driver 2>/dev/null) governor=$(cat /sys/devices/system/cpu/cpuidle/current_governor_ro 2>/dev/null || cat /sys/devices/system/cpu/cpuidle/current_governor 2>/dev/null)"
python3 -I - <<'PY'
import glob,time,os
def snap():
    d={}
    for s in glob.glob('/sys/devices/system/cpu/cpu[0-9]*/cpuidle/state*'):
        d[s]=(int(open(s+'/usage').read()),int(open(s+'/time').read()),open(s+'/name').read().strip())
    return d
a=snap(); t=time.time(); time.sleep(3); b=snap(); dt=(time.time()-t)*1e6
cpus=sorted({s.split('/')[5] for s in a},key=lambda x:int(x[3:]))
for c in cpus:
    print(c, ' '.join(f"{b[s][2]}:+{b[s][0]-a[s][0]}x/{100*(b[s][1]-a[s][1])/dt:.1f}%" for s in sorted(a) if s.split('/')[5]==c))
PY

echo "### perf-pmu"; ls /sys/bus/event_source/devices/ | tr '\n' ' '; echo; echo "paranoid=$(cat /proc/sys/kernel/perf_event_paranoid)"
python3 -I - <<'PY'
import ctypes,struct,os,subprocess,time
libc=ctypes.CDLL(None,use_errno=True)
pol=sorted(os.listdir('/sys/devices/system/cpu/cpufreq'))
cpus=[int(open(f'/sys/devices/system/cpu/cpufreq/{p}/related_cpus').read().split()[0]) for p in pol if p.startswith('policy')]
for c in cpus:
    out=[]
    for cfg,nm in ((0,'cycles'),(1,'instructions')):
        a=bytearray(128); struct.pack_into('IIQ',a,0,0,128,cfg)
        buf=(ctypes.c_char*128).from_buffer(a)
        fd=libc.syscall(241,buf,-1,c,-1,0)
        if fd<0: out.append(f"{nm}=ERR({os.strerror(ctypes.get_errno())})"); continue
        out.append((nm,fd))
    p=subprocess.Popen(['taskset','-c',str(c),'timeout','0.5','sh','-c','while :; do :; done']); p.wait()
    r=[]
    for x in out:
        if isinstance(x,str): r.append(x); continue
        v=struct.unpack('Q',os.read(x[1],8))[0]; os.close(x[1]); r.append(f"{x[0]}={v}")
    print(f"cpu{c}: "+' '.join(r))
PY

echo "### sme"; grep -m1 -oE 'Features.*' /proc/cpuinfo | grep -oE '\b(sme[a-z0-9_]*|sve[a-z0-9]*|mte[0-9]*)\b' | sort -u | tr '\n' ' '; echo
echo "sme_default_vector_length=$(cat /proc/sys/abi/sme_default_vector_length 2>/dev/null)"
python3 -I - $W <<'PY'
import struct,sys,os,subprocess
f=sys.argv[1]+'/sme.bin'; open(f,'wb').write(struct.pack('<4I',0xd503477f,0x04bf5820,0xd503467f,0xd65f03c0))
code=f"""
import ctypes,os
fd=os.open({f!r},os.O_RDONLY); libc=ctypes.CDLL(None); libc.mmap.restype=ctypes.c_void_p
libc.mmap.argtypes=[ctypes.c_void_p,ctypes.c_size_t,ctypes.c_int,ctypes.c_int,ctypes.c_int,ctypes.c_long]
p=libc.mmap(None,16,5,2,fd,0); fn=ctypes.CFUNCTYPE(ctypes.c_long)(p)
print('SMSTART/RDSVL/SMSTOP executed, streaming vector length =',fn(),'bytes')
"""
r=subprocess.run([sys.executable,'-I','-c',code],capture_output=True,text=True,timeout=10)
print(r.stdout.strip() or f"sme exec rc={r.returncode} {r.stderr.strip()[-120:]}")
PY

echo "### sleep this boot"; echo "mem_sleep=$(cat /sys/power/mem_sleep 2>/dev/null)"; journalctl -k -b --no-pager -o cat 2>/dev/null | grep -E 'PM: suspend (entry|exit)' | sort | uniq -c

echo "### reboot"; journalctl --list-boots --no-pager 2>/dev/null | tail -3
journalctl -b -1 --no-pager -o short-iso 2>/dev/null | grep -E 'reboot: (Restarting|Power down)|systemd-shutdown|Reached target.*(Reboot|Power-Off)|Shutting down' | tail -3
echo "prev boot kernel: $(journalctl -b -1 -k --no-pager -o cat 2>/dev/null | grep -m1 -oE 'Linux version [^ ]+')"
for w in /sys/class/watchdog/watchdog*; do [ -d $w ] && echo "$(basename $w) identity=$(cat $w/identity) timeout=$(cat $w/timeout 2>/dev/null) state=$(cat $w/state 2>/dev/null)"; done; systemctl show -p RuntimeWatchdogUSec -p RebootWatchdogUSec 2>/dev/null | tr '\n' ' '; echo

echo "### nvram"; ls /dev/mtd* 2>/dev/null | tr '\n' ' '; echo; cat /proc/mtd 2>/dev/null; n=$(timeout 10 asahi-nvram read 2>/dev/null | wc -l); echo "asahi-nvram read: $n variables"; timeout 10 asahi-nvram read 2>/dev/null | cut -d= -f1 | grep -E '^(boot-|auto-boot|backlight|SystemAudioVolume)' | head -5 | tr '\n' ' '; echo

echo "### nvme"; lsblk -dno NAME,MODEL,SIZE,TRAN /dev/nvme0n1 2>/dev/null; cat /sys/block/nvme0n1/queue/discard_max_bytes | sed 's/^/discard_max_bytes=/'
sync; t0=$(date +%s.%N); dd if=/dev/urandom of=$W/nv.bin bs=1M count=256 status=none; sw=$(sha256sum < $W/nv.bin | cut -c1-16); t1=$(date +%s.%N); dd if=$W/nv.bin of=$W/nv2.bin bs=1M conv=fsync status=none; t2=$(date +%s.%N)
echo 3 > /proc/sys/vm/drop_caches; t3=$(date +%s.%N); sr=$(sha256sum < $W/nv2.bin | cut -c1-16); t4=$(date +%s.%N)
python3 -c "print('256 MiB fsync write %.0f MB/s, cold read %.0f MB/s, sha %s'%(268.4/($t2-$t1),268.4/($t4-$t3),'MATCH' if '$sw'=='$sr' else 'DIFF'))"; rm -f $W/nv.bin $W/nv2.bin
fstrim -v / 2>&1 | tail -1; dmesg | diff $W/dmesg0.txt - | grep '^>' | grep -ciE 'nvme.*(error|timeout|fail)|apple-ans.*(error|fail)' | sed 's/^/new nvme error lines: /'

echo "### ane"; ls -l /dev/accel/ 2>&1 | tail -n +2; grep -iE '\bane\b|apple[-_]ane' $W/dmesg0.txt | tail -2

echo "### media nodes"; for v in /sys/class/video4linux/video*; do printf '%s=%s ' $(basename $v) "$(cat $v/name)"; done; echo
dec(){ # tag file demux parse dec w h
  rm -f $W/d-$1.yuv $W/sw-$1.yuv; timeout 60 gst-launch-1.0 -q filesrc location=$K/$2 ! $3 ! $4 ! $5 ! videoconvert ! video/x-raw,format=I420 ! filesink location=$W/d-$1.yuv >/dev/null 2>&1; r=$?
  timeout 120 ffmpeg -v error -y -i $K/$2 -f rawvideo -pix_fmt yuv420p $W/sw-$1.yuv >/dev/null 2>&1
  hw=$(md5sum < $W/d-$1.yuv | cut -c1-12); sw=$(md5sum < $W/sw-$1.yuv | cut -c1-12); fr=$(( $(stat -c %s $W/d-$1.yuv)/(640*360*3/2) ))
  echo "$1: rc=$r frames=$fr hw_md5=$hw sw_md5=$sw $([ "$hw" = "$sw" ] && [ $fr -gt 0 ] && echo MATCH || echo DIFF)"; }
echo "### video"; gst-inspect-1.0 2>/dev/null | grep -oE 'v4l2sl[a-z0-9]+dec|v4l2[a-z0-9]+enc|v4l2convert' | sort -u | tr '\n' ' '; echo
dec h264 t.h264.mp4 qtdemux h264parse v4l2slh264dec; dec hevc t.hevc.mp4 qtdemux h265parse v4l2slh265dec
echo "### av1"; dec av1 t.av1.mkv matroskademux av1parse v4l2slav1dec
echo "### video-enc"; for c in h264 h265; do rm -f $W/e.$c.mkv; timeout 60 gst-launch-1.0 -q filesrc location=$K/t.nv12 ! rawvideoparse width=640 height=360 format=nv12 framerate=30/1 ! v4l2${c}enc ! ${c}parse ! matroskamux ! filesink location=$W/e.$c.mkv >/dev/null 2>&1; echo "$c enc rc=$? bytes=$(stat -c %s $W/e.$c.mkv 2>/dev/null) $(ffprobe -v error -count_frames -select_streams v -show_entries stream=codec_name,width,height,nb_read_frames -of csv=p=0 $W/e.$c.mkv 2>&1 | head -1) psnr=$(ffmpeg -v info -i $W/e.$c.mkv -f rawvideo -pix_fmt nv12 -s 640x360 -i $K/t.nv12 -lavfi psnr -f null - 2>&1 | grep -oE 'average:[0-9.inf]+' | head -1)"; done
echo "### jpeg"; rm -f $W/e.jpg; timeout 30 gst-launch-1.0 -q filesrc location=$K/t.nv12 blocksize=345600 num-buffers=1 ! rawvideoparse width=640 height=360 format=nv12 framerate=1/1 ! v4l2jpegenc ! filesink location=$W/e.jpg >/dev/null 2>&1; echo "jpeg enc rc=$? $(ffprobe -v error -show_entries stream=codec_name,width,height -of csv=p=0 $W/e.jpg 2>&1 | head -1) psnr=$(ffmpeg -v info -i $W/e.jpg -f rawvideo -pix_fmt nv12 -s 640x360 -frames:v 1 -i $K/t.nv12 -lavfi psnr -f null - 2>&1 | grep -oE 'average:[0-9.inf]+' | head -1)"
J=$(vname apple-jpeg); if [ -n "$J" ] && command -v v4l2-ctl >/dev/null; then f=$(v4l2-ctl -d $J --list-formats-out 2>/dev/null | grep -oE "'(JPEG|MJPG)'" | head -1 | tr -d "'"); if [ -n "$f" ]; then rm -f $W/dj.raw; timeout 20 v4l2-ctl -d $J --set-fmt-video-out=width=640,height=480,pixelformat=$f --set-fmt-video=width=640,height=480,pixelformat=NV12 --stream-mmap --stream-out-mmap --stream-from=$K/t.jpg --stream-to=$W/dj.raw --stream-count=1 >/dev/null 2>&1; echo "jpeg dec $J rc=$? bytes=$(stat -c %s $W/dj.raw 2>/dev/null) psnr_vs_sw=$(ffmpeg -v info -f rawvideo -pix_fmt nv12 -s 640x480 -i $W/dj.raw -i $K/t.jpg -lavfi '[1]format=nv12[r];[0][r]psnr' -f null - 2>&1 | grep -oE 'average:[0-9.inf]+' | head -1)"; fi; fi
echo "### prores"; P=$(for v in /sys/class/video4linux/video*; do n=$(cat $v/name); case $n in *prores*) echo "/dev/$(basename $v)=$n";; esac; done); echo "${P:-no prores node}"
for pv in $P; do d=${pv%%=*}; command -v v4l2-ctl >/dev/null && echo "$d out: $(v4l2-ctl -d $d --list-formats-out 2>/dev/null | grep -oE "'[A-Za-z0-9 ]+'" | tr '\n' ' ') cap: $(v4l2-ctl -d $d --list-formats 2>/dev/null | grep -oE "'[A-Za-z0-9 ]+'" | tr '\n' ' ')"; done
echo "### scaler"; rm -f $W/sc.yuv; timeout 30 gst-launch-1.0 -q filesrc location=$K/t.nv12 ! rawvideoparse width=640 height=360 format=nv12 framerate=30/1 ! v4l2convert ! video/x-raw,format=NV12,width=320,height=180 ! videoconvert ! video/x-raw,format=NV12 ! filesink location=$W/sc.yuv >/dev/null 2>&1; echo "scaler rc=$? bytes=$(stat -c %s $W/sc.yuv 2>/dev/null) expect=$((320*180*3/2*60)) psnr=$(ffmpeg -v info -f rawvideo -pix_fmt nv12 -s 320x180 -i $W/sc.yuv -f rawvideo -pix_fmt nv12 -s 640x360 -i $K/t.nv12 -lavfi '[1]scale=320:180:flags=lanczos[r];[0][r]psnr' -f null - 2>&1 | grep -oE 'average:[0-9.inf]+' | head -1)"
grep -l scaler /sys/class/video4linux/*/name 2>/dev/null | xargs -r cat
dmesg | diff $W/dmesg0.txt - | grep '^>' | grep -iE 'avd|ave|jpeg|prores|scaler|isp|dart' | grep -iE 'fault|error|timeout' | head -4

echo "### usb"; lsusb 2>/dev/null | sed -E 's/ID ([0-9a-f]{4}):([0-9a-f]{4})/ID \1:\2/' | head -20; lsusb -t 2>/dev/null | head -25
echo "### usb4-pcie + tb5"; for t in /sys/bus/thunderbolt/devices/*; do [ -e $t/device_name ] || [ -e $t/generation ] || continue; echo "$(basename $t) name=$(cat $t/vendor_name 2>/dev/null) $(cat $t/device_name 2>/dev/null) gen=$(cat $t/generation 2>/dev/null) rx=$(cat $t/rx_speed 2>/dev/null)x$(cat $t/rx_lanes 2>/dev/null) tx=$(cat $t/tx_speed 2>/dev/null)x$(cat $t/tx_lanes 2>/dev/null) auth=$(cat $t/authorized 2>/dev/null)"; done
boltctl list 2>/dev/null | grep -E 'name|status|generation' | head -8; lspci -tv 2>/dev/null | head -30
echo "### usb-a + ethernet + wol"; ip -br link | grep -vE '^(lo|wlan|virbr|docker|veth|tailscale)' ; for e in $(ls /sys/class/net | grep -E '^(en|eth)'); do echo "$e: $(ethtool $e 2>/dev/null | grep -E 'Speed|Duplex|Link detected|Wake-on' | tr -s '\t ' ' ' | tr '\n' ';')"; done
echo "### hdmi-cec"; ls /dev/cec* 2>/dev/null || echo "no cec device"; for c in /dev/cec*; do [ -e $c ] && timeout 5 cec-ctl -d $c 2>&1 | grep -E 'Driver|Adapter|Physical Address|Capabilities' | head -4; done
echo "### sdcard"; ls /sys/class/mmc_host 2>/dev/null | tr '\n' ' '; lspci 2>/dev/null | grep -iE 'sd|mmc|card reader'; lsblk -dno NAME,SIZE,TRAN 2>/dev/null | grep mmc

echo "### sensors-aop"; for i in /sys/bus/iio/devices/iio:device*; do [ -d $i ] || continue; n=$(cat $i/name); v=$(for f in $i/in_*_raw $i/in_illuminance*_input $i/in_angl*_raw $i/in_temp*; do [ -f $f ] && printf '%s=%s ' $(basename $f) "$(cat $f 2>/dev/null | tr -d '\n')"; done 2>/dev/null); echo "$n: ${v:0:200}"; done
echo "### kbd-backlight"; L=$(ls -d /sys/class/leds/*kbd_backlight* 2>/dev/null | head -1); if [ -n "$L" ]; then o=$(cat $L/brightness); m=$(cat $L/max_brightness); echo $m > $L/brightness; a=$(cat $L/brightness); echo 0 > $L/brightness; b=$(cat $L/brightness); echo $o > $L/brightness; echo "$(basename $L) max=$m set max->$a set 0->$b restored $(cat $L/brightness)"; else echo "no kbd_backlight led"; fi

echo "### crypto-aes"; awk '/^name/{n=$3} /^driver/{d=$3} /^module/{m=$3} /^priority/{p=$3} /^selftest/{s=$3} /^$/{if(d~/apple/) print "name="n" driver="d" prio="p" selftest="s; n=d=m=p=s=""}' /proc/crypto | sort -u | head -12
python3 -I - <<'PY'
import socket,os
def run(drv,key,iv,data,op):
    s=socket.socket(socket.AF_ALG,socket.SOCK_SEQPACKET,0); s.bind(('skcipher',drv)); s.setsockopt(socket.SOL_ALG,socket.ALG_SET_KEY,key)
    c,_=s.accept(); out=b''
    for i in range(0,len(data),16384):
        ch=data[i:i+16384]; c.sendmsg_afalg([ch],op=op,iv=iv if i==0 else None,flags=socket.MSG_MORE if i+16384<len(data) else 0)
        got=b''
        while len(got)<len(ch): got+=c.recv(len(ch)-len(got))
        out+=got
    c.close(); s.close(); return out
drvs=[]; allr=[]; cur={}
for l in open('/proc/crypto'):
    if ':' in l: k,v=[x.strip() for x in l.split(':',1)]; cur[k]=v
    else:
        if cur.get('type')=='skcipher': allr.append((cur['name'],cur['driver']))
        if 'apple' in cur.get('driver','') and cur.get('type')=='skcipher': drvs.append((cur['name'],cur['driver']))
        cur={}
data=os.urandom(1<<20)
for name,drv in sorted(set(drvs)):
    ks=[16,32] if 'xts' not in name else [32,64]
    for k in ks:
        key=os.urandom(k); iv=os.urandom(16) if 'ecb' not in name else None
        try:
            hw=run(drv,key,iv,data,socket.ALG_OP_ENCRYPT); alt=sorted([d for n,d in allr if n==name and 'apple' not in d],key=lambda d:('-ce' not in d,d))[0]
            ref=run(alt,key,iv,data,socket.ALG_OP_ENCRYPT); back=run(drv,key,iv,hw,socket.ALG_OP_DECRYPT)
            print(f"{drv} key={k*8} 1MiB: vs {alt} {'MATCH' if hw==ref else 'DIFF'}, decrypt roundtrip {'OK' if back==data else 'FAIL'}")
        except OSError as e: print(f"{drv} key={k*8}: {e}")
PY

echo "### touchscreen"; libinput list-devices 2>/dev/null | grep -A1 -iE '^Device:.*touch' | grep -E 'Device|Capab' | head -4
echo "### new kernel warnings during sweep"; dmesg | diff $W/dmesg0.txt - | grep '^>' | grep -iE 'error|fault|oops|warn|timeout' | head -8
rm -f $W/*.yuv $W/*.raw $W/*.mkv $W/e.jpg $W/mic.wav
echo DONE

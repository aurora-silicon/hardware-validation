#!/bin/bash
# hvsweep2.sh (root, kit at /var/lib/aurora-test/bsync-kit): BOARD-SYNC 12-05 pass 2. Silent, self-restoring.
# GPU benches as the desktop user, decode vs reference YUVs (made with ffmpeg on the buildbox), scaler, dm-crypt AES vs CPU AES,
# ProRes HW decode/encode, SEP trusted key, internal mics, Type-C port map, boot/sleep history on this kernel.
set -u; K=$(cd "$(dirname "$0")" && pwd); W=/var/lib/aurora-test/hvsweep; mkdir -p $W; chmod 777 $W; cd $W || exit 1
U=$(loginctl list-sessions --no-legend | awk '$3!="gdm"&&$3!="root"&&$3!~/^gdm-/&&$4=="seat0"{print $3; exit}'); U=${U:-$(getent passwd 1000 | cut -d: -f1)}; UID_=$(id -u $U)
R="runuser -u $U -- env XDG_RUNTIME_DIR=/run/user/$UID_ DBUS_SESSION_BUS_ADDRESS=unix:path=/run/user/$UID_/bus WAYLAND_DISPLAY=wayland-0 HOME=$(getent passwd $U | cut -d: -f6)"
vname(){ for d in /sys/class/video4linux/video*; do [ "$(cat $d/name)" = "$1" ] && { echo /dev/$(basename $d); return; }; done; }
psnr(){ ffmpeg -v info -f rawvideo -pix_fmt $1 -s $2 -i $3 -f rawvideo -pix_fmt $1 -s $2 -i $4 -lavfi psnr -f null - 2>&1 | grep -oE 'average:[0-9.inf]+' | head -1; }
echo "HOST $(tr -d '\0' </proc/device-tree/model) kernel=$(uname -r) stage2=$(tr -d '\0' </proc/device-tree/chosen/asahi,m1n1-stage2-version 2>/dev/null) date=$(date -u +%FT%TZ) user=$U"
dmesg > $W/dmesg0.txt

echo "### gpu"; S=$(loginctl list-sessions --no-legend | awk -v u=$U '$3==u{print $1; exit}'); echo "user session=$S type=$(loginctl show-session "$S" -p Type --value 2>/dev/null)"
$R timeout 60 $K/bin/gpubench-vk --test render.light --depths 1 --warmup-ms 100 --runs 2 --run-ms 200 > $W/gb-vk.txt 2>&1; vr=$?
$R timeout 60 $K/bin/gpubench-gl --test render.light --depths 1 --runs 1 --run-ms 300 > $W/gb-gl.txt 2>&1; gr=$?
python3 -I - $W/gb-vk.txt $W/gb-gl.txt <<'PY'
import json,sys
for f in sys.argv[1:]:
    for l in open(f, errors='replace'):
        try: j=json.loads(l)
        except Exception: continue
        e=j.get('executor',{}); m=j.get('metrics',{}).get('us_per_submit',{})
        print(f"{j.get('test')} api={e.get('api')} renderer={e.get('renderer') or e.get('device')} version={e.get('version','')[:60]} us_per_submit_median={m.get('median')}")
PY
tail -n 2 $W/gb-vk.txt | grep -viE '^\{' | head -2; echo "gpubench render.light vk rc=$vr gl rc=$gr"
echo "### gpu-rt-mesh"; $R timeout 120 $K/bin/gpubench-rt-vk --test rt.rays --param preset=medium --param kind=coherent --depths 1 --warmup-ms 200 --runs 3 --run-ms 250 > $W/gb-rt.txt 2>&1; rr=$?
grep -vE '^\{' $W/gb-rt.txt | tail -n 3; python3 -I -c "
import json
for l in open('$W/gb-rt.txt',errors='replace'):
    try: j=json.loads(l)
    except Exception: continue
    print('rt.rays', {k:v.get('median') for k,v in j.get('metrics',{}).items() if isinstance(v,dict)})" 2>/dev/null | head -2; echo "gpubench rt.rays rc=$rr"
echo "new gpu fault lines: $(dmesg | diff $W/dmesg0.txt - | grep '^>' | grep -iE 'asahi|agx|gpu' | grep -ciE 'fault|timeout|crash|recover|error')"

dec(){ # tag file demux parse dec
  rm -f $W/d-$1.yuv; timeout 60 gst-launch-1.0 -q filesrc location=$K/$2 ! $3 ! $4 ! $5 ! videoconvert ! video/x-raw,format=I420 ! filesink location=$W/d-$1.yuv >/dev/null 2>&1; r=$?
  [ -s $W/d-$1.yuv ] || { echo "$1: rc=$r no output"; return; }
  hw=$(md5sum < $W/d-$1.yuv | cut -c1-12); ref=$(md5sum < $K/ref-$1.yuv | cut -c1-12); fr=$(( $(stat -c %s $W/d-$1.yuv)/(640*360*3/2) ))
  echo "$1: rc=$r frames=$fr hw_md5=$hw ref_md5=$ref $([ "$hw" = "$ref" ] && echo BIT-EXACT || echo "DIFF psnr_vs_ref=$(psnr yuv420p 640x360 $W/d-$1.yuv $K/ref-$1.yuv)")"; rm -f $W/d-$1.yuv; }
echo "### video"; gst-inspect-1.0 2>/dev/null | grep -oE 'v4l2sl[a-z0-9]+dec' | sort -u | tr '\n' ' '; echo
dec h264 t.h264.mp4 qtdemux h264parse v4l2slh264dec; dec hevc t.hevc.mp4 qtdemux h265parse v4l2slh265dec; dec vp9 t.vp9.webm matroskademux vp9parse v4l2slvp9dec
echo "### av1"; gst-inspect-1.0 v4l2slav1dec >/dev/null 2>&1 && dec av1 t.av1.mkv matroskademux av1parse v4l2slav1dec || echo "no v4l2slav1dec element (no AV1 decoder exposed)"

echo "### scaler"; rm -f $W/sc.yuv; timeout 30 gst-launch-1.0 -q filesrc location=$K/t.nv12 ! rawvideoparse width=640 height=360 format=nv12 framerate=30/1 ! v4l2convert ! video/x-raw,format=NV12,width=320,height=180 ! videoconvert ! video/x-raw,format=I420,width=320,height=180 ! filesink location=$W/sc.yuv >/dev/null 2>&1; r=$?
ffmpeg -v error -y -f rawvideo -pix_fmt nv12 -s 640x360 -i $K/t.nv12 -vf scale=320:180:flags=bilinear -f rawvideo -pix_fmt yuv420p $W/scref.yuv
echo "scaler 640x360->320x180 NV12 rc=$r bytes=$(stat -c %s $W/sc.yuv 2>/dev/null) expect=$((320*180*3/2*60)) psnr_vs_ffmpeg_bilinear=$(psnr yuv420p 320x180 $W/sc.yuv $W/scref.yuv)"; rm -f $W/sc.yuv $W/scref.yuv

echo "### crypto-aes (dm-crypt, apple driver vs CPU driver, bit-exact ciphertext)"
if dmesg | grep -q "Internal error: Oops"; then echo "SKIP: this boot already has a kernel Oops; no module loads (loop/dm_crypt) on a tainted boot"; else
python3 -I - <<'PY'
import os,subprocess,hashlib
cur={}; rows=[]
for l in open('/proc/crypto'):
    if ':' in l: k,v=[x.strip() for x in l.split(':',1)]; cur[k]=v
    else:
        if cur.get('type')=='skcipher': rows.append((cur['name'],cur['driver']))
        cur={}
apple=[(n,d) for n,d in rows if 'apple' in d and n in ('cbc(aes)','ctr(aes)','xts(aes)')]
if not apple: print("no apple skcipher driver registered")
W='/var/lib/aurora-test/hvsweep'; sz=8<<20
def sh(c): return subprocess.run(c,shell=True,capture_output=True,text=True)
for name,drv in sorted(set(apple)):
    ref=sorted([d for n,d in rows if n==name and 'apple' not in d],key=lambda d:('-ce' not in d,d))[0]
    for kb in (16,32):
        key=os.urandom(kb*(2 if 'xts' in name else 1)).hex(); plain=os.urandom(sz); open(W+'/plain.bin','wb').write(plain); out={}
        for tag,d in (('hw',drv),('ref',ref)):
            img=f'{W}/dmc-{tag}.img'; open(img,'wb').truncate(sz)
            L=sh(f'losetup -f --show {img}').stdout.strip(); dm=f'bsync-{tag}'
            r=sh(f'dmsetup create {dm} --table "0 {sz//512} crypt capi:{d}-plain64 {key} 0 {L} 0"')
            if r.returncode: print(f"{d}: dmsetup failed: {r.stderr.strip()[:120]}"); sh(f'losetup -d {L}'); continue
            sh(f'dd if={W}/plain.bin of=/dev/mapper/{dm} bs=1M oflag=direct status=none; sync')
            sh('echo 3 > /proc/sys/vm/drop_caches'); back=open(f'/dev/mapper/{dm}','rb').read(sz)
            sh(f'dmsetup remove {dm}'); sh(f'losetup -d {L}'); ct=open(img,'rb').read(); os.remove(img)
            out[tag]=(hashlib.sha256(ct).hexdigest()[:12], back==plain)
        if len(out)==2:
            print(f"{name} key={kb*8}{'x2' if 'xts' in name else ''} 8MiB: {drv} ct={out['hw'][0]} vs {ref} ct={out['ref'][0]} {'BIT-EXACT' if out['hw'][0]==out['ref'][0] else 'DIFF'}; decrypt roundtrip hw={'OK' if out['hw'][1] else 'FAIL'}")
os.path.exists(W+'/plain.bin') and os.remove(W+'/plain.bin')
PY
fi
grep -E 'cbc-aes-apple|ctr-aes-apple|xts-aes-apple' /proc/crypto | head -3; echo "apple driver refcnt/use: $(grep -A4 -E 'driver.*apple' /proc/crypto | grep -E 'refcnt' | tr -s ' ' | tr '\n' ' ')"

echo "### prores"; D=$(vname apple-prores-decode); E=$(vname apple-prores); echo "dec=$D enc=$E"
if [ -n "$D" ] && command -v v4l2-ctl >/dev/null; then rm -f $W/pd.nv16
  timeout 20 v4l2-ctl -d $D --set-fmt-video-out=width=640,height=360,pixelformat=PRES --set-fmt-video=width=640,height=360,pixelformat=NV16 --stream-mmap --stream-out-mmap --stream-from=$K/t.prores.frame --stream-to=$W/pd.nv16 --stream-count=1 > $W/pd.txt 2>&1; r=$?
  echo "prores HW decode rc=$r bytes=$(stat -c %s $W/pd.nv16 2>/dev/null) psnr_vs_ffmpeg_decode=$(psnr nv16 640x360 $W/pd.nv16 $K/ref-prores.nv16)"; tail -n 2 $W/pd.txt | tr -d '<>' | head -2; fi
if [ -n "$E" ] && command -v v4l2-ctl >/dev/null; then rm -f $W/pe.bin
  timeout 20 v4l2-ctl -d $E --set-fmt-video-out=width=640,height=360,pixelformat=NV16 --set-fmt-video=width=640,height=360,pixelformat=PRES --stream-mmap --stream-out-mmap --stream-from=$K/src.nv16 --stream-to=$W/pe.bin --stream-count=1 > $W/pe.txt 2>&1; r=$?
  python3 -I - $W/pe.bin <<'PY'
import sys,struct
d=open(sys.argv[1],'rb').read() if __import__('os').path.exists(sys.argv[1]) else b''
i=d.find(b'icpf'); print(f"prores HW encode bytes={len(d)} icpf_at={i}")
if i>=4:
    n=int.from_bytes(d[i-4:i],'big'); f=d[i-4:i-4+n]
    # wrap the frame in a minimal mov via ffmpeg is heavy; decode the raw frame with ffmpeg's prores decoder through the 'data' path instead
    open(sys.argv[1]+'.frame','wb').write(f)
PY
  if [ -s $W/pe.bin.frame ]; then python3 -I - $W/pe.bin.frame $W/pe.dec.nv16 <<'PY'
import subprocess,sys
# decode one raw ProRes frame: ffmpeg reads it as a raw 'prores' stream? no raw demuxer exists, so mux it with the ffmpeg CLI from a tiny mov built by hand is overkill:
# use the nut-free path: '-f rawvideo' is wrong for compressed data; instead feed through the image2 demuxer with codec prores.
r=subprocess.run(['ffmpeg','-v','error','-y','-f','image2','-c:v','prores','-i',sys.argv[1],'-f','rawvideo','-pix_fmt','nv16',sys.argv[2]],capture_output=True,text=True)
print('ffmpeg decode of HW frame rc',r.returncode,r.stderr.strip()[:120])
PY
  echo "prores HW encode -> ffmpeg decode psnr_vs_source=$(psnr nv16 640x360 $W/pe.dec.nv16 $K/src.nv16)"; fi
  tail -n 1 $W/pe.txt | head -1; rm -f $W/pe.bin* $W/pe.dec.nv16 $W/pd.nv16; fi
[ -n "$D$E" ] && ! command -v v4l2-ctl >/dev/null && echo "v4l2-ctl not installed: ProRes nodes present, stream test not run"
dmesg | diff $W/dmesg0.txt - | grep '^>' | grep -iE 'prores|avd|scaler|aes|sio|dart' | grep -iE 'fault|error|timeout' | head -4

echo "### sep"; keyctl session bsync sh -c 'k=$(keyctl add trusted bsync "new 32" @s 2>&1); echo "trusted key add (session keyring): $k"; case "$k" in [0-9]*) b=$(keyctl pipe $k | wc -c); keyctl pipe $k > /dev/null; echo "sealed blob bytes=$b"; keyctl unlink $k @s >/dev/null;; esac' 2>&1
echo "trusted source=$(cat /sys/module/trusted/parameters/source 2>/dev/null)"

echo "### mics"; $R pactl list sources short 2>/dev/null | grep -v monitor; src=$($R pactl list sources short 2>/dev/null | awk '{print $2}' | grep -vE 'monitor|usb|DisplayLink|bluez' | grep -iE 'sgv2.mic|mic|Mic' | head -1); echo "internal source=$src"
if [ -n "$src" ]; then rm -f $W/mic.wav; timeout 8 $R pw-record --target "$src" --rate 48000 --channels 1 $W/mic.wav >/dev/null 2>&1 & sleep 4; kill %+ 2>/dev/null; wait
python3 -I - $W/mic.wav <<'PY'
import wave,math,sys,array
try:
  w=wave.open(sys.argv[1]); sw=w.getsampwidth(); d=w.readframes(w.getnframes()); a=array.array({2:'h',4:'i'}[sw]); a.frombytes(d[:len(d)//sw*sw])
  s=[x/float(2**(8*sw-1)) for x in a[int(len(a)*0.2):]]; rms=math.sqrt(sum(x*x for x in s)/max(1,len(s)))
  print("internal mic rms %.1f dBFS over %d samples (room ambience)"%(20*math.log10(rms+1e-12),len(s)))
except Exception as e: print("mic read failed",e)
PY
rm -f $W/mic.wav; fi

echo "### camera (gst)"; C=$(vname apple-isp); [ -n "$C" ] && { rm -f $W/cam.raw; timeout 25 gst-launch-1.0 -q v4l2src device=$C num-buffers=20 ! video/x-raw,format=NV12 ! filesink location=$W/cam.raw >/dev/null 2>&1; echo "gst capture rc=$? bytes=$(stat -c %s $W/cam.raw 2>/dev/null) distinct_bytes=$(head -c 300000 $W/cam.raw 2>/dev/null | od -An -tu1 | tr -s ' ' '\n' | sort -u | wc -l)"; rm -f $W/cam.raw; }

echo "### type-c ports"; for p in /sys/class/typec/port[0-9]; do [ -d $p ] || continue; dv=$(readlink -f $p/device); of=$(cat $dv/of_node/name 2>/dev/null); lbl=$(tr -d '\0' < $dv/of_node/connector/label 2>/dev/null); psy=$(ls $dv/power_supply 2>/dev/null | tr '\n' ' ')
  echo "$(basename $p) dev=$(basename $dv) of=$of label=${lbl:-?} psy=$psy online=$(cat $dv/power_supply/*/online 2>/dev/null | tr '\n' ' ') dr=$(cat $p/data_role) pr=$(cat $p/power_role) opmode=$(cat $p/power_operation_mode) partner=$([ -d $p/$(basename $p)-partner ] && echo yes || echo no)"; done
for n in /proc/device-tree/soc/spmi*/usb-pd@* /proc/device-tree/soc/i2c*/usb-pd@*; do [ -d $n ] && echo "$(basename $n): $(for c in $n/connector*; do [ -d $c ] && tr -d '\0' < $c/label 2>/dev/null; echo -n ' '; done) magsafe=$(ls $n | grep -ciE magsafe)"; done 2>/dev/null
echo "macsmc-ac: online=$(cat /sys/class/power_supply/macsmc-ac/online 2>/dev/null); battery status=$(cat /sys/class/power_supply/macsmc-battery/status 2>/dev/null) current_now=$(cat /sys/class/power_supply/macsmc-battery/current_now 2>/dev/null)"
grep -hE 'MagSafe|magsafe' $W/dmesg0.txt | tail -3

echo "### boot + sleep history"; python3 -I - <<'PY'
import subprocess,re
b=subprocess.run(['journalctl','--list-boots','--no-pager','-o','json'],capture_output=True,text=True).stdout
import json
try: boots=json.loads(b)
except Exception: boots=[]
for e in boots[-12:]:
    i=e.get('index');
    k=subprocess.run(['journalctl','-b',str(i),'-k','--no-pager','-o','cat','-g','Linux version'],capture_output=True,text=True).stdout
    kv=(re.search(r'Linux version (\S+)',k) or [None,'?'])[1]
    s=subprocess.run(['journalctl','-b',str(i),'--no-pager','-o','cat','-g','systemd-shutdown|reboot: Restarting|reboot: Power down|Reached target System (Reboot|Power-Off)|Shutting down'],capture_output=True,text=True).stdout
    sl=subprocess.run(['journalctl','-b',str(i),'-k','--no-pager','-o','cat','-g','PM: suspend (entry|exit)'],capture_output=True,text=True).stdout
    se=len(re.findall(r'suspend entry \(s2idle\)',sl)); de=len(re.findall(r'suspend entry \(deep\)',sl)); ex=len(re.findall(r'suspend exit',sl))
    end='poweroff' if re.search(r'Power-Off|Power down',s) else ('reboot' if re.search(r'Reboot|Restarting|systemd-shutdown',s) else 'unclean/none')
    print(f"boot {i:>3} kernel={kv} end={end} s2idle={se} deep={de} exits={ex}")
PY
echo DONE

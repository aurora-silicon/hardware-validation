#!/bin/bash
# spkrow.sh <mac-id> [volume%]  (root, on the target): audible SGv2 speaker row through the protected sink ONLY.
# Plays 5 s pink noise + 6 s log sweep 200 Hz-4 kHz (both -20 dBFS) into sgv2.voicing.<mac> at the given volume
# (default 50 %), logs speakerguardd (system + session) lines, restores volume/mute. Refuses non-sgv2 sinks.
set -u
M=$1; V=${2:-50}; S=sgv2.voicing.$M; O=/var/lib/aurora-test/bsync/spk; mkdir -p $O; chown user: $O
U=$(id -u user); run(){ runuser -u user -- env XDG_RUNTIME_DIR=/run/user/$U "$@"; }
run pactl list short sinks | awk '{print $2}' | grep -qx "$S" || { echo "REFUSE: no $S sink (SGv2 not offering the speakers)"; exit 3; }
python3 -I - $O/sig.wav <<'P'
import wave,random,struct,math,sys
r=48000; out=[]
random.seed(7); b=[0.0]*7
for i in range(r*5):                       # pink noise (Paul Kellet filter)
    w=random.uniform(-1,1)
    b[0]=0.99886*b[0]+w*0.0555179; b[1]=0.99332*b[1]+w*0.0750759; b[2]=0.96900*b[2]+w*0.1538520
    b[3]=0.86650*b[3]+w*0.3104856; b[4]=0.55000*b[4]+w*0.5329522; b[5]=-0.7616*b[5]-w*0.0168980
    out.append((sum(b[:6])+b[6]+w*0.5362)*0.11); b[6]=w*0.115926
out+=[0.0]*(r//2)
f0,f1,T=200.0,4000.0,6.0; k=math.log(f1/f0)
for i in range(int(r*T)):                 # log sweep
    t=i/r; out.append(math.sin(2*math.pi*f0*T/k*(math.exp(t*k/T)-1)))
g=0.1; n=len(out); w=wave.open(sys.argv[1],'wb'); w.setnchannels(2); w.setsampwidth(2); w.setframerate(r)
fr=bytearray()
for i,x in enumerate(out):
    env=min(1,i/2400,(n-i)/2400); s=max(-32767,min(32767,int(g*32767*x*env))); fr+=struct.pack('<hh',s,s)
w.writeframes(bytes(fr)); w.close()
P
v0=$(run pactl get-sink-volume $S | grep -o '[0-9]*%' | head -1); m0=$(run pactl get-sink-mute $S | awk '{print $2}')
echo "$(date +%T) sink $S before: vol $v0 mute $m0; speakerguardd-v2 $(rpm -q speakerguardd-v2)"
T0=$(date '+%F %T'); sleep 1
run pactl set-sink-mute $S 0; run pactl set-sink-volume $S ${V}%
echo "$(date +%T) play start (vol ${V}%)"; run timeout 20 pw-play --target $S $O/sig.wav; echo "$(date +%T) play rc=$?"
run pactl set-sink-volume $S ${v0:-0%}; [ "$m0" = yes ] && run pactl set-sink-mute $S 1
echo "$(date +%T) restored: vol $(run pactl get-sink-volume $S | grep -o '[0-9]*%' | head -1) mute $(run pactl get-sink-mute $S | awk '{print $2}')"
sleep 2
echo "--- speakerguardd (system) since $T0:"; journalctl -u speakerguardd-v2 --since "$T0" --no-pager -o short-precise | sed 's/^[A-Z][a-z][a-z] [0-9]* //'
echo "--- speakerguardd-session since $T0:"; journalctl _SYSTEMD_USER_UNIT=speakerguardd-v2-session.service --since "$T0" --no-pager -o short-precise | sed 's/^[A-Z][a-z][a-z] [0-9]* //'
echo "--- trip/fault/refuse words since $T0: $(journalctl --since "$T0" --no-pager | grep -i -c -E 'trip|refus|fault|over.?temp|excursion|clip|withdrawn|latch')"
journalctl --since "$T0" --no-pager | grep -i -E 'trip|refus|fault|over.?temp|excursion|clip|withdrawn|latch' | tail -5
for d in /sys/class/hwmon/hwmon*; do case $(cat $d/name) in tas27*|cs35*|sn012*) echo "amp $(tr -d '\0' < $d/device/of_node/sound-name-prefix 2>/dev/null) temp=$(( $(cat $d/temp1_input 2>/dev/null || echo 0) / 1000 ))C";; esac; done

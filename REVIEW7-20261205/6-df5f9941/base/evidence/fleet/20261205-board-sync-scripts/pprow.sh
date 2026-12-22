#!/bin/bash
# pprow.sh: per-profile row (root). For each profile: set it via power-profiles-daemon, read the kernel platform
# profile, then a 6 s one-thread spin pinned to the first CPU of each policy; sample cpuinfo_cur_freq at +4 s.
pw(){ for h in /sys/class/hwmon/hwmon*; do [ "$(cat $h/name 2>/dev/null)" = macsmc_hwmon ] || continue; for f in $h/power*_label; do l=$(cat $f); case "$l" in *"Total System"*|*PSTR*|*"System Total"*) echo "$l=$(( $(cat ${f%_label}_input) / 1000 ))mW";; esac; done; done | head -2 | tr '\n' ' '; }
PP="org.freedesktop.UPower.PowerProfiles /org/freedesktop/UPower/PowerProfiles org.freedesktop.UPower.PowerProfiles"
ppget(){ busctl get-property $PP ActiveProfile | cut -d'"' -f2; }
ppset(){ busctl set-property $PP ActiveProfile s "$1"; }
orig=$(ppget)
echo "kernel=$(uname -r) start profile=$orig; policies: $(for p in /sys/devices/system/cpu/cpufreq/policy*; do echo -n "$(basename $p)[$(cat $p/related_cpus)] hwmax=$(cat $p/cpuinfo_max_freq) "; done)"
for prof in balanced power-saver performance balanced; do
  ppset $prof || { echo "set $prof failed"; continue; }; sleep 3
  echo "## ppd=$(ppget) tuned=$(tuned-adm active 2>/dev/null | cut -d: -f2 | tr -d ' ') platform-profile=$(cat /sys/class/platform-profile/*/profile) idle: $(pw)"
  for p in /sys/devices/system/cpu/cpufreq/policy*; do
    c=$(cut -d' ' -f1 $p/related_cpus)
    taskset -c $c timeout 6 sh -c 'while :; do :; done' & pid=$!; sleep 4
    echo "  $(basename $p) cpu$c 1T spin: cur=$(cat /sys/devices/system/cpu/cpu$c/cpufreq/cpuinfo_cur_freq 2>/dev/null || cat $p/scaling_cur_freq) scaling_max=$(cat $p/scaling_max_freq) $(pw)"
    wait $pid 2>/dev/null
  done
done
ppset $orig; echo "restored profile=$(ppget) platform-profile=$(cat /sys/class/platform-profile/*/profile)"

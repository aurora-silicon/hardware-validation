#!/bin/bash
# ppgpu.sh (root): GPU leg of the power profiles: headless vkmark (as user 1000) under each profile,
# GPU power (SMC "GPU PP1b") and total system power sampled at +6 s, and vkmark's score.
h=$(for x in /sys/class/hwmon/hwmon*; do [ "$(cat $x/name)" = macsmc_hwmon ] && echo $x; done | head -1)
g=$(grep -l "GPU PP1b" $h/power*_label); g=${g%_label}_input; t=$(grep -l "Total System" $h/power*_label); t=${t%_label}_input
orig=$(powerprofilesctl get)
for prof in balanced power-saver balanced; do
  powerprofilesctl set $prof; sleep 3
  runuser -u user -- timeout 40 vkmark --winsys headless -b shading:shading=phong:duration=12 > /tmp/vkm.$$ 2>&1 & pid=$!
  sleep 8; gp=$(( $(cat $g) / 1000 )); tp=$(( $(cat $t) / 1000 ))
  wait $pid; rc=$?
  echo "## ppd=$(powerprofilesctl get) platform-profile=$(cat /sys/class/platform-profile/*/profile) vkmark rc=$rc GPU=${gp}mW total=${tp}mW | $(grep -E "shading|Score" /tmp/vkm.$$ | tr -s ' ' | tr '\n' ' ')"
  rm -f /tmp/vkm.$$
done
powerprofilesctl set $orig; echo "restored $(powerprofilesctl get) / $(cat /sys/class/platform-profile/*/profile)"

# mask.py: filter for hvsweep logs: masks MAC/BT addresses, drops lines naming serials/ECID/UDID.
import re,sys
for l in sys.stdin:
    if re.search(r'serial|ecid|udid', l, re.I): continue
    sys.stdout.write(re.sub(r'\b([0-9A-Fa-f]{2}[:-]){5}[0-9A-Fa-f]{2}\b','XX:XX:XX:XX:XX:XX',l))

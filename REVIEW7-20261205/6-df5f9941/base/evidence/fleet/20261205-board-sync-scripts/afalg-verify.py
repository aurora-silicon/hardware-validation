#!/usr/bin/python3 -I
# afalg-verify.py <dir>: recompute every case of afalg-aes.py with OpenSSL and compare bit for bit.
import json, subprocess, sys
O = sys.argv[1]; ok = bad = 0
for c in json.load(open(f"{O}/cases.json")):
    data = open(f"{O}/{c['name']}.in", "rb").read(); hw = open(f"{O}/{c['name']}.hw", "rb").read()
    cmd = ["openssl", "enc", "-e" if c["enc"] else "-d", f"-aes-{len(c['key'])*4}-{c['mode']}", "-K", c["key"], "-nopad", "-nosalt"]
    if c["iv"]: cmd += ["-iv", c["iv"]]
    sw = subprocess.run(cmd, input=data, capture_output=True, check=True).stdout
    if sw == hw: ok += 1
    else: bad += 1; print("MISMATCH", c["name"])
print(f"apple-sio (AF_ALG on the Mac) vs OpenSSL {subprocess.run(['openssl','version'],capture_output=True,text=True).stdout.strip()}: {ok} bit-exact, {bad} mismatches")

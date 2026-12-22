#!/usr/bin/python3 -I
# afalg-aes.py: bit-exact check of the kernel's ecb/cbc/ctr(aes) (highest priority = apple-sio on Apple SoCs) via AF_ALG
# against OpenSSL. No module load if algif_skcipher is built in. Encrypt + decrypt, keys 128/192/256, sizes up to 1 MiB.
import socket, os, subprocess, time
def refcnt(drv):
    blk = open("/proc/crypto").read().split("\n\n")
    for b in blk:
        if f"driver       : {drv}\n" in b + "\n":
            return int(b.split("refcnt       : ")[1].split("\n")[0])
def afalg(mode, key, iv, data, enc, probe=None):
    s = socket.socket(socket.AF_ALG, socket.SOCK_SEQPACKET, 0)
    s.bind(("skcipher", f"{mode}(aes)")); s.setsockopt(socket.SOL_ALG, socket.ALG_SET_KEY, key)
    c, _ = s.accept()
    if probe is not None: probe.append(refcnt(f"{mode}-aes-apple-sio"))
    op = socket.ALG_OP_ENCRYPT if enc else socket.ALG_OP_DECRYPT
    out = bytearray(); CH = 65536
    for off in range(0, len(data), CH):          # one AF_ALG operation per 64 KiB, IV carried like one long message
        chunk = data[off:off+CH]
        if iv: c.sendmsg_afalg([chunk], op=op, iv=iv)
        else: c.sendmsg_afalg([chunk], op=op)
        r = c.recv(len(chunk)); out += r
        if mode == "cbc": iv = (r if enc else chunk)[-16:]
        elif mode == "ctr": iv = ((int.from_bytes(iv, "big") + (len(chunk) + 15) // 16) % (1 << 128)).to_bytes(16, "big")
    c.close(); s.close(); return bytes(out)
def ossl(mode, key, iv, data, enc):
    cmd = ["openssl", "enc", "-e" if enc else "-d", f"-aes-{len(key)*8}-{mode}", "-K", key.hex(), "-nopad", "-nosalt"]
    if iv: cmd += ["-iv", iv.hex()]
    return subprocess.run(cmd, input=data, capture_output=True, check=True).stdout
import sys, json
O = sys.argv[1]; os.makedirs(O, exist_ok=True); cases = []; probes = []; t_hw = 0.0
for mode in ("ecb", "cbc", "ctr"):
    idle = refcnt(f"{mode}-aes-apple-sio")
    for kl in (16, 24, 32):
        for n in (16, 4096, 65536, 1 << 20):
            if mode == "ctr" and n == 16: n = 37
            key, iv, data = os.urandom(kl), (None if mode == "ecb" else os.urandom(16)), os.urandom(n)
            for enc in (True, False):
                p = []; t0 = time.time(); hw = afalg(mode, key, iv, data, enc, p); t_hw += time.time() - t0
                name = f"{mode}-{kl*8}-{n}-{'enc' if enc else 'dec'}"
                open(f"{O}/{name}.in", "wb").write(data); open(f"{O}/{name}.hw", "wb").write(hw)
                cases.append(dict(name=name, mode=mode, key=key.hex(), iv=iv.hex() if iv else None, enc=enc))
                probes.append((mode, idle, p[0]))
json.dump(cases, open(f"{O}/cases.json", "w"), indent=0)
for m in ("ecb", "cbc", "ctr"):
    r = [x for x in probes if x[0] == m]
    print(f"{m}(aes) -> {m}-aes-apple-sio refcnt idle {r[0][1]}, while an AF_ALG tfm is open {sorted(set(x[2] for x in r))}")
print(f"{len(cases)} cases written to {O} (verify with afalg-verify.py on another host); hw wall {t_hw:.2f} s")

#!/usr/bin/env python3
# SPDX-License-Identifier: GPL-2.0-only
"""Telemetry sampler, fio parser, xART diff checker, and report generator
for the FileVault-in-LUKS multi-Mac non-destructive validation kit.
"""

import argparse
import ast
import datetime
import glob
import json
import math
import os
import re
import signal
import statistics
import sys
import time
from pathlib import Path

STOP_SAMPLING = False


def _handle_stop(_signum, _frame):
    global STOP_SAMPLING
    STOP_SAMPLING = True


def _read_text(path):
    try:
        return Path(path).read_text(encoding="utf-8", errors="replace").strip()
    except OSError:
        return None


def discover_power_sensors(sys_root="/sys"):
    """Discover macsmc-hwmon and power_supply wattage sensors under sys_root."""
    sensors = []
    hwmon_glob = os.path.join(sys_root, "class", "hwmon", "hwmon*")
    for hdir in sorted(glob.glob(hwmon_glob)):
        drv_name = _read_text(os.path.join(hdir, "name")) or os.path.basename(hdir)
        for pfile in sorted(glob.glob(os.path.join(hdir, "power*_input"))):
            base = os.path.basename(pfile)
            chan = base.replace("_input", "")
            label = _read_text(os.path.join(hdir, f"{chan}_label")) or chan
            sensors.append({
                "id": f"hwmon:{drv_name}:{chan}",
                "driver": drv_name,
                "label": label,
                "kind": "hwmon_uw",
                "path": pfile,
            })

    ps_glob = os.path.join(sys_root, "class", "power_supply", "*")
    for pdir in sorted(glob.glob(ps_glob)):
        ps_name = os.path.basename(pdir)
        pnow = os.path.join(pdir, "power_now")
        vnow = os.path.join(pdir, "voltage_now")
        cnow = os.path.join(pdir, "current_now")
        if os.path.exists(pnow):
            sensors.append({
                "id": f"psu:{ps_name}:power_now",
                "driver": ps_name,
                "label": f"{ps_name} power_now",
                "kind": "psu_uw",
                "path": pnow,
            })
        elif os.path.exists(vnow) and os.path.exists(cnow):
            sensors.append({
                "id": f"psu:{ps_name}:vi",
                "driver": ps_name,
                "label": f"{ps_name} V*I",
                "kind": "psu_vi",
                "vpath": vnow,
                "cpath": cnow,
            })
    return sensors


def read_sensor_watts(sensor):
    """Return instantaneous sensor reading in Watts, or None on read error."""
    kind = sensor["kind"]
    if kind in ("hwmon_uw", "psu_uw"):
        raw = _read_text(sensor["path"])
        if raw is None:
            return None
        try:
            return abs(int(raw)) / 1_000_000.0
        except ValueError:
            return None
    if kind == "psu_vi":
        vraw = _read_text(sensor["vpath"])
        craw = _read_text(sensor["cpath"])
        if vraw is None or craw is None:
            return None
        try:
            return abs(int(vraw) * int(craw)) / 1_000_000_000_000.0
        except ValueError:
            return None
    return None


def read_proc_stat_cpu(proc_stat="/proc/stat"):
    """Parse aggregate cpu line from /proc/stat."""
    text = _read_text(proc_stat)
    if not text:
        return None
    for line in text.splitlines():
        if line.startswith("cpu "):
            parts = line.split()[1:]
            vals = [int(x) for x in parts[:8]]
            while len(vals) < 8:
                vals.append(0)
            return {
                "user": vals[0] + vals[1],
                "system": vals[2] + vals[5] + vals[6],
                "idle": vals[3],
                "iowait": vals[4],
                "steal": vals[7],
                "total": sum(vals),
            }
    return None


def compute_cpu_pct(start_cpu, end_cpu):
    """Compute CPU utilization breakdown between two /proc/stat snapshots."""
    if not start_cpu or not end_cpu:
        return {
            "cpu_busy_pct": None,
            "cpu_user_pct": None,
            "cpu_sys_pct": None,
            "cpu_iowait_pct": None,
        }
    dt = end_cpu["total"] - start_cpu["total"]
    if dt <= 0:
        return {
            "cpu_busy_pct": 0.0,
            "cpu_user_pct": 0.0,
            "cpu_sys_pct": 0.0,
            "cpu_iowait_pct": 0.0,
        }
    d_user = end_cpu["user"] - start_cpu["user"]
    d_sys = end_cpu["system"] - start_cpu["system"]
    d_idle = end_cpu["idle"] - start_cpu["idle"]
    d_iow = end_cpu["iowait"] - start_cpu["iowait"]
    busy = dt - d_idle - d_iow
    return {
        "cpu_busy_pct": round(100.0 * busy / dt, 2),
        "cpu_user_pct": round(100.0 * d_user / dt, 2),
        "cpu_sys_pct": round(100.0 * d_sys / dt, 2),
        "cpu_iowait_pct": round(100.0 * d_iow / dt, 2),
    }


def _percentile(sorted_vals, pct):
    if not sorted_vals:
        return None
    if len(sorted_vals) == 1:
        return sorted_vals[0]
    k = (len(sorted_vals) - 1) * (pct / 100.0)
    lo = math.floor(k)
    hi = math.ceil(k)
    if lo == hi:
        return sorted_vals[int(k)]
    return sorted_vals[lo] + (sorted_vals[hi] - sorted_vals[lo]) * (k - lo)


def summarize_samples(vals):
    if not vals:
        return None
    s = sorted(vals)
    return {
        "samples": len(s),
        "mean_w": round(statistics.fmean(s), 3),
        "median_w": round(statistics.median(s), 3),
        "p95_w": round(_percentile(s, 95.0), 3),
        "min_w": round(s[0], 3),
        "max_w": round(s[-1], 3),
    }


def select_primary_power_channel(channels):
    """Pick the best non-zero system power channel across M1-M5 Macs.

    Laptops/minis expose System Total (PSTR); some desktops (e.g. Studio) report
    PSTR=0 and expose real input power on DC In (PD0R/PDTR).
    """
    scored = []
    for ch in channels:
        stats = ch.get("stats")
        if not stats or stats["mean_w"] <= 0.05:
            continue
        drv = ch["driver"].lower()
        lbl = ch["label"].lower()
        is_smc = "macsmc" in drv
        priority = 100
        if is_smc and ("system total" in lbl or "total system" in lbl or lbl == "pstr"):
            priority = 1
        elif is_smc and ("dc in" in lbl or "pd0r" in lbl or "pdtr" in lbl or "wall" in lbl):
            priority = 2
        elif is_smc and ("soc" in lbl or "total" in lbl or "power" in lbl):
            priority = 3
        elif is_smc:
            priority = 4
        elif ch["id"].startswith("psu:"):
            priority = 5
        scored.append((priority, -stats["mean_w"], ch))
    if not scored:
        return None
    scored.sort(key=lambda item: (item[0], item[1]))
    return scored[0][2]


def cmd_sample_power(args):
    global STOP_SAMPLING
    STOP_SAMPLING = False
    signal.signal(signal.SIGTERM, _handle_stop)
    signal.signal(signal.SIGINT, _handle_stop)

    sensors = discover_power_sensors(args.sys_root)
    buckets = {s["id"]: [] for s in sensors}

    t0 = time.monotonic()
    ramp_done = args.ramp <= 0.0
    cpu_start = read_proc_stat_cpu(args.proc_stat) if ramp_done else None

    while not STOP_SAMPLING:
        now = time.monotonic()
        elapsed = now - t0
        if args.duration > 0 and elapsed >= args.duration:
            break
        if args.pid > 0:
            try:
                os.kill(args.pid, 0)
            except OSError:
                break
        if not ramp_done and elapsed >= args.ramp:
            ramp_done = True
            cpu_start = read_proc_stat_cpu(args.proc_stat)
        if ramp_done:
            for s in sensors:
                w = read_sensor_watts(s)
                if w is not None:
                    buckets[s["id"]].append(w)
        sleep_step = min(args.interval, 0.25)
        if args.duration > 0:
            rem = args.duration - (time.monotonic() - t0)
            if rem <= 0:
                break
            sleep_step = min(sleep_step, rem)
        time.sleep(max(0.01, sleep_step))

    cpu_end = read_proc_stat_cpu(args.proc_stat)
    elapsed_total = round(time.monotonic() - t0, 3)

    channels = []
    for s in sensors:
        st = summarize_samples(buckets[s["id"]])
        channels.append({
            "id": s["id"],
            "driver": s["driver"],
            "label": s["label"],
            "stats": st,
        })

    primary = select_primary_power_channel(channels)
    payload = {
        "elapsed_s": elapsed_total,
        "ramp_s": args.ramp,
        "interval_s": args.interval,
        "primary_channel": {
            "id": primary["id"],
            "driver": primary["driver"],
            "label": primary["label"],
            **primary["stats"],
        } if primary else None,
        "cpu": compute_cpu_pct(cpu_start, cpu_end),
        "channels": channels,
    }
    Path(args.out).parent.mkdir(parents=True, exist_ok=True)
    Path(args.out).write_text(json.dumps(payload, indent=2) + "\n", encoding="utf-8")


def parse_fio_result(fio_doc):
    """Aggregate bandwidth, IOPS, and p50/p99 latency from fio JSON output."""
    jobs = fio_doc.get("jobs", [])
    if not jobs:
        raise ValueError("fio JSON contains no jobs")

    total_bw_bytes = 0.0
    total_iops = 0.0
    p50_list = []
    p99_list = []
    io_engine = fio_doc.get("global options", {}).get("ioengine", "")

    for job in jobs:
        if not io_engine:
            io_engine = job.get("job options", {}).get("ioengine", "")
        for direction in ("read", "write"):
            d = job.get(direction, {})
            io_bytes = d.get("io_bytes", 0)
            if io_bytes <= 0 and d.get("iops", 0) <= 0:
                continue
            bw_b = d.get("bw_bytes")
            if bw_b is None:
                bw_b = d.get("bw", 0) * 1024.0
            total_bw_bytes += float(bw_b)
            total_iops += float(d.get("iops", 0.0))
            clat = d.get("clat_ns", {})
            pct = clat.get("percentile", {})
            if "50.000000" in pct:
                p50_list.append(float(pct["50.000000"]) / 1000.0)
            if "99.000000" in pct:
                p99_list.append(float(pct["99.000000"]) / 1000.0)

    bw_mib_s = total_bw_bytes / (1024.0 * 1024.0)
    return {
        "ioengine": io_engine or "unknown",
        "bw_mib_s": round(bw_mib_s, 2),
        "iops": round(total_iops, 1),
        "lat_p50_us": round(statistics.fmean(p50_list), 1) if p50_list else None,
        "lat_p99_us": round(statistics.fmean(p99_list), 1) if p99_list else None,
    }


def cmd_parse_fio(args):
    fio_doc = json.loads(Path(args.fio_json).read_text(encoding="utf-8"))
    perf = parse_fio_result(fio_doc)

    power_doc = None
    if args.power_json and os.path.exists(args.power_json):
        power_doc = json.loads(Path(args.power_json).read_text(encoding="utf-8"))
    idle_doc = None
    if args.idle_json and os.path.exists(args.idle_json):
        idle_doc = json.loads(Path(args.idle_json).read_text(encoding="utf-8"))

    primary = (power_doc or {}).get("primary_channel")
    idle_primary = (idle_doc or {}).get("primary_channel")
    mean_w = primary["mean_w"] if primary else None
    idle_w = idle_primary["mean_w"] if idle_primary else None
    delta_w = round(mean_w - idle_w, 3) if (mean_w is not None and idle_w is not None) else None
    mib_per_j = round(perf["bw_mib_s"] / mean_w, 2) if (mean_w and mean_w > 0) else None
    iops_per_w = round(perf["iops"] / mean_w, 1) if (mean_w and mean_w > 0) else None

    result = {
        "arm": args.arm,
        "workload": args.workload,
        "pass_index": args.pass_index,
        **perf,
        "power_sensor": primary["label"] if primary else None,
        "power_w_mean": mean_w,
        "power_w_median": primary["median_w"] if primary else None,
        "power_w_p95": primary["p95_w"] if primary else None,
        "idle_w_mean": idle_w,
        "power_delta_w": delta_w,
        "mib_per_joule": mib_per_j,
        "iops_per_watt": iops_per_w,
        "cpu": (power_doc or {}).get("cpu", {}),
    }
    Path(args.out).parent.mkdir(parents=True, exist_ok=True)
    Path(args.out).write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")


# apfs-xart-inspect.py inspects one 6 MiB .gl extent, in 0x9000-byte slots.
XART_SLOTS = 0x600000 // 0x9000
RECORDS = "gigalocker_records_slot_kind_length_revision_crc_valid"


def _extract_xart_fields(text):
    fields = {}
    for line in text.splitlines():
        if line.startswith("INCOMPLETE:"):
            raise ValueError("incomplete inspector output")
        if "=" in line:
            k, v = line.split("=", 1)
            key = k.strip()
            if key in fields and key in {"sep_store", "inspect_status", "raw_sha256", RECORDS}:
                raise ValueError(f"duplicate {key}")
            fields[key] = v.strip()
    if not fields.get("sep_store", "").startswith("/dev/"):
        raise ValueError("missing SEP store")
    if fields.get("inspect_status", "complete") != "complete":
        raise ValueError("xART inspection failed")
    if not re.fullmatch(r"[0-9a-fA-F]{64}", fields.get("raw_sha256", "")):
        raise ValueError("missing or invalid raw_sha256")
    return fields


def _free_slots(fields):
    try:
        rows = ast.literal_eval(fields.get(RECORDS, ""))
    except (ValueError, SyntaxError, RecursionError) as exc:
        raise ValueError("missing or malformed xART slot table") from exc
    if not isinstance(rows, list) or not rows or len(rows) > XART_SLOTS:
        raise ValueError("invalid xART slot count")
    seen = set()
    for row in rows:
        if (not isinstance(row, tuple) or len(row) != 5 or row[4] is not True
                or any(type(v) is not int for v in row[:4])):
            raise ValueError("malformed or CRC-invalid xART record")
        slot, kind, length, revision, _ = row
        if (not 0 <= slot < XART_SLOTS or slot in seen or not 1 <= kind <= 4
                or not 1 <= length <= 0x8000 or not 0 <= revision < 2**64):
            raise ValueError("invalid xART record or duplicate slot")
        seen.add(slot)
    return XART_SLOTS - len(seen)


def cmd_check_xart(args):
    try:
        fields = _extract_xart_fields(Path(args.snapshot).read_text(encoding="utf-8"))
        free = _free_slots(fields)
        if free < 16:
            raise ValueError(f"only {free} free xART slots (need at least 16)")
    except (OSError, ValueError) as exc:
        print(f"xART preflight refused: {exc}", file=sys.stderr)
        sys.exit(2)


def diff_xart_texts(before_text, after_text):
    """Only complete, independently valid snapshots can establish equality."""
    snapshots = []
    errors = []
    for name, text in (("before", before_text), ("after", after_text)):
        try:
            fields = _extract_xart_fields(text)
            _free_slots(fields)
            snapshots.append(fields)
        except ValueError as exc:
            errors.append(f"{name}: {exc}")
            snapshots.append({})
    before, after = snapshots
    changes = []
    if not errors:
        for key in sorted(before.keys() | after.keys()):
            if before.get(key) != after.get(key):
                changes.append({
                    "field": key,
                    "before": before.get(key),
                    "after": after.get(key),
                })
    return {
        "zero_mutations": not errors and not changes,
        "errors": errors,
        "changed_fields": changes,
        "before_fields": len(before),
        "after_fields": len(after),
    }


def cmd_diff_xart(args):
    def read_snapshot(path):
        try:
            return Path(path).read_text(encoding="utf-8")
        except (OSError, UnicodeError):
            return ""

    res = diff_xart_texts(read_snapshot(args.before), read_snapshot(args.after))
    Path(args.out).parent.mkdir(parents=True, exist_ok=True)
    Path(args.out).write_text(json.dumps(res, indent=2) + "\n", encoding="utf-8")
    if not res["zero_mutations"]:
        print(f"xART snapshots changed or incomplete, see {args.out}", file=sys.stderr)
        sys.exit(2)


def _load_json_if_exists(path):
    p = Path(path)
    if not p.exists():
        return None
    try:
        return json.loads(p.read_text(encoding="utf-8"))
    except (OSError, ValueError):
        return None


def _aggregate_bench(bench_dir):
    """Group benchmark arm/workload runs (averaging ABBA passes if repeated)."""
    rows = []
    for jf in sorted(glob.glob(os.path.join(bench_dir, "result-*.json"))):
        doc = _load_json_if_exists(jf)
        if doc:
            rows.append(doc)
    grouped = {}
    for r in rows:
        key = (r["workload"], r["arm"])
        grouped.setdefault(key, []).append(r)

    summary = {}
    for (workload, arm), items in grouped.items():
        def avg_field(name, ndigits=2):
            vals = [x[name] for x in items if x.get(name) is not None]
            return round(statistics.fmean(vals), ndigits) if vals else None

        cpu_busy = [x.get("cpu", {}).get("cpu_busy_pct") for x in items
                    if x.get("cpu", {}).get("cpu_busy_pct") is not None]
        summary.setdefault(workload, {})[arm] = {
            "runs": len(items),
            "ioengine": items[0].get("ioengine"),
            "bw_mib_s": avg_field("bw_mib_s", 2),
            "iops": avg_field("iops", 1),
            "lat_p50_us": avg_field("lat_p50_us", 1),
            "lat_p99_us": avg_field("lat_p99_us", 1),
            "power_sensor": items[0].get("power_sensor"),
            "power_w_mean": avg_field("power_w_mean", 3),
            "power_delta_w": avg_field("power_delta_w", 3),
            "mib_per_joule": avg_field("mib_per_joule", 2),
            "cpu_busy_pct": round(statistics.fmean(cpu_busy), 2) if cpu_busy else None,
        }

    comparisons = {}
    for workload, arms in summary.items():
        ans = arms.get("ans")
        sw = arms.get("sw")
        raw = arms.get("raw")
        comp = {}
        if ans and sw and sw.get("bw_mib_s"):
            comp["ans_vs_sw_bw_pct"] = round(
                100.0 * (ans["bw_mib_s"] - sw["bw_mib_s"]) / sw["bw_mib_s"], 2)
        if ans and raw and raw.get("bw_mib_s"):
            comp["ans_vs_raw_pct"] = round(100.0 * ans["bw_mib_s"] / raw["bw_mib_s"], 2)
        if sw and raw and raw.get("bw_mib_s"):
            comp["sw_vs_raw_pct"] = round(100.0 * sw["bw_mib_s"] / raw["bw_mib_s"], 2)
        if ans and sw and ans.get("power_w_mean") is not None and sw.get("power_w_mean") is not None:
            comp["ans_vs_sw_power_delta_w"] = round(ans["power_w_mean"] - sw["power_w_mean"], 3)
        if ans and sw and ans.get("cpu_busy_pct") is not None and sw.get("cpu_busy_pct") is not None:
            comp["ans_vs_sw_cpu_delta_pct"] = round(ans["cpu_busy_pct"] - sw["cpu_busy_pct"], 2)
        comparisons[workload] = comp

    return {"raw_runs": rows, "by_workload": summary, "comparisons": comparisons}


def _fmt(val, suffix=""):
    if val is None:
        return "n/a"
    return f"{val}{suffix}"


def build_report(report_dir):
    rdir = Path(report_dir)
    preflight = _load_json_if_exists(rdir / "preflight.json") or {}
    setup = _load_json_if_exists(rdir / "setup.json")
    sleep = _load_json_if_exists(rdir / "sleep.json")
    tamper = _load_json_if_exists(rdir / "tamper.json")
    pkg_update = _load_json_if_exists(rdir / "pkg-update.json")
    idle = _load_json_if_exists(rdir / "bench" / "idle.json")
    bench_diff = _load_json_if_exists(rdir / "xart-diff-bench.json") or {}
    boot_checks = []
    for bf in sorted(glob.glob(str(rdir / "verify-boot-*.json"))):
        doc = _load_json_if_exists(bf)
        if doc:
            boot_checks.append(doc)
    bench = _aggregate_bench(str(rdir / "bench")) if (rdir / "bench").exists() else None

    def phase_status(doc):
        if doc is None:
            return "NOT_RUN"
        return "PASS" if doc.get("passed") else "FAIL"

    boot_by_kind = {b.get("boot_kind", "unknown"): b for b in boot_checks}
    checklist = {
        "a_reboot_autounlock": phase_status(boot_by_kind.get("reboot")),
        "a_cold_boot_autounlock": phase_status(boot_by_kind.get("cold-boot")),
        "a_sleep_s2idle_survival": phase_status(sleep),
        "b_tamper_refusal_and_fallback": phase_status(tamper),
        "c_pkg_update_initrd_reseal": phase_status(pkg_update),
        "d_throughput_and_power_bench": (
            "NOT_RUN" if not bench else
            "PASS" if bench["by_workload"] and bench_diff.get("zero_mutations") is True else "FAIL"
        ),
    }

    report = {
        "schema_version": 1,
        "generated_utc": datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ"),
        "host": preflight.get("host", {}),
        "stack": preflight.get("stack", {}),
        "checklist": checklist,
        "preflight": preflight,
        "setup": setup,
        "boot_checks": boot_checks,
        "sleep": sleep,
        "tamper": tamper,
        "pkg_update": pkg_update,
        "idle_power": idle,
        "bench": bench,
        "bench_xart_diff": bench_diff,
    }

    # Build Markdown summary
    host = report["host"]
    lines = [
        f"# FileVault-in-LUKS Validation Report — {host.get('model', 'Unknown Mac')}",
        "",
        f"- **Generated (UTC):** {report['generated_utc']}",
        f"- **Hostname:** `{host.get('hostname', 'unknown')}`",
        f"- **Model / Compatible:** `{host.get('model', 'unknown')}` / `{host.get('compatible', 'unknown')}`",
        f"- **Kernel:** `{host.get('kernel_release', 'unknown')}`",
        f"- **Firmware / OS-Env:** `{host.get('firmware_version', 'unknown')}`",
        f"- **System firmware:** `{host.get('system_firmware_version', 'unknown')}`",
        f"- **NVMe HW-Wrapped Keys:** `{preflight.get('nvme_hw_wrapped_keys', 'unknown')}`",
        f"- **Power Sensor:** `{((idle or {}).get('primary_channel') or {}).get('label', 'n/a')}` "
        f"(idle `{_fmt(((idle or {}).get('primary_channel') or {}).get('mean_w'), ' W')}`)",
        "",
        "## Validation Checklist",
        "",
        "| Checklist Item | Status | Notes |",
        "| --- | --- | --- |",
        f"| (a1) Auto-unlock across reboot | **{checklist['a_reboot_autounlock']}** | "
        f"{(boot_by_kind.get('reboot') or {}).get('note', '-')} |",
        f"| (a2) Auto-unlock across cold start | **{checklist['a_cold_boot_autounlock']}** | "
        f"{(boot_by_kind.get('cold-boot') or {}).get('note', '-')} |",
        f"| (a3) Deep sleep / S2Idle survival | **{checklist['a_sleep_s2idle_survival']}** | "
        f"{(sleep or {}).get('note', '-')} |",
        f"| (b) Tamper refusal + passphrase/recovery fallback | **{checklist['b_tamper_refusal_and_fallback']}** | "
        f"{(tamper or {}).get('note', '-')} |",
        f"| (c) Package-manager update / initrd rebuild / reseal | **{checklist['c_pkg_update_initrd_reseal']}** | "
        f"{(pkg_update or {}).get('note', '-')} |",
        f"| (d) Matched throughput & power vs SW LUKS2 | **{checklist['d_throughput_and_power_bench']}** | "
        f"{len((bench or {}).get('raw_runs', []))} fio runs recorded |",
        "",
    ]

    if bench and bench["by_workload"]:
        lines.extend([
            "## Matched Throughput & System Power (Btrfs on File-Backed Loops and Optional ANS Partition)",
            "",
            "| Workload | Arm | BW (MiB/s) | IOPS | p99 Lat (us) | Sys Power (W) | Delta-W | CPU % | MiB/J |",
            "| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |",
        ])
        for wl in ("seq_read_1m", "seq_write_1m", "rand_read_4k", "rand_write_4k"):
            arms = bench["by_workload"].get(wl, {})
            for arm in ("raw", "ans", "sw"):
                m = arms.get(arm)
                if not m:
                    continue
                lines.append(
                    f"| `{wl}` | `{arm}` | {_fmt(m['bw_mib_s'])} | {_fmt(m['iops'])} | "
                    f"{_fmt(m['lat_p99_us'])} | {_fmt(m['power_w_mean'])} | "
                    f"{_fmt(m['power_delta_w'])} | {_fmt(m['cpu_busy_pct'], '%')} | "
                    f"{_fmt(m['mib_per_joule'])} |"
                )
        lines.extend([
            "",
            "### ANS vs SW LUKS2 (`aes-xts-plain64`) Delta",
            "",
            "| Workload | ANS vs SW BW | ANS % of Raw | SW % of Raw | ANS vs SW Power | ANS vs SW CPU |",
            "| --- | ---: | ---: | ---: | ---: | ---: |",
        ])
        for wl in ("seq_read_1m", "seq_write_1m", "rand_read_4k", "rand_write_4k"):
            c = bench["comparisons"].get(wl, {})
            if not c:
                continue
            lines.append(
                f"| `{wl}` | {_fmt(c.get('ans_vs_sw_bw_pct'), '%')} | "
                f"{_fmt(c.get('ans_vs_raw_pct'), '%')} | {_fmt(c.get('sw_vs_raw_pct'), '%')} | "
                f"{_fmt(c.get('ans_vs_sw_power_delta_w'), ' W')} | "
                f"{_fmt(c.get('ans_vs_sw_cpu_delta_pct'), '%')} |"
            )
        lines.append("")

    return report, "\n".join(lines) + "\n"


def cmd_summarize(args):
    report, md = build_report(args.report_dir)
    Path(args.out_json).parent.mkdir(parents=True, exist_ok=True)
    Path(args.out_md).parent.mkdir(parents=True, exist_ok=True)
    Path(args.out_json).write_text(json.dumps(report, indent=2) + "\n", encoding="utf-8")
    Path(args.out_md).write_text(md, encoding="utf-8")


def main():
    parser = argparse.ArgumentParser(description="FileVault-in-LUKS validation telemetry helper")
    sub = parser.add_subparsers(dest="cmd", required=True)

    p_pow = sub.add_parser("sample-power")
    p_pow.add_argument("--duration", type=float, default=0.0)
    p_pow.add_argument("--interval", type=float, default=0.25)
    p_pow.add_argument("--ramp", type=float, default=0.0)
    p_pow.add_argument("--pid", type=int, default=0)
    p_pow.add_argument("--sys-root", default="/sys")
    p_pow.add_argument("--proc-stat", default="/proc/stat")
    p_pow.add_argument("--out", required=True)
    p_pow.set_defaults(func=cmd_sample_power)

    p_fio = sub.add_parser("parse-fio")
    p_fio.add_argument("--fio-json", required=True)
    p_fio.add_argument("--power-json", default="")
    p_fio.add_argument("--idle-json", default="")
    p_fio.add_argument("--workload", required=True)
    p_fio.add_argument("--arm", required=True)
    p_fio.add_argument("--pass-index", type=int, default=1)
    p_fio.add_argument("--out", required=True)
    p_fio.set_defaults(func=cmd_parse_fio)

    p_check = sub.add_parser("check-xart")
    p_check.add_argument("snapshot")
    p_check.set_defaults(func=cmd_check_xart)

    p_xart = sub.add_parser("diff-xart")
    p_xart.add_argument("--before", required=True)
    p_xart.add_argument("--after", required=True)
    p_xart.add_argument("--out", required=True)
    p_xart.set_defaults(func=cmd_diff_xart)

    p_sum = sub.add_parser("summarize")
    p_sum.add_argument("--report-dir", required=True)
    p_sum.add_argument("--out-json", required=True)
    p_sum.add_argument("--out-md", required=True)
    p_sum.set_defaults(func=cmd_summarize)

    args = parser.parse_args()
    args.func(args)


if __name__ == "__main__":
    main()

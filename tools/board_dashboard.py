"""History and static HTML for the board audit. Inputs are the scored board objects."""
import json
import re
from collections import Counter, defaultdict
from datetime import date
from html import escape
from pathlib import Path
from string import Template
from urllib.parse import quote

GITHUB = "https://github.com/aurora-silicon"
OUTSIDE = ("Kernel", "Aura", "Mesa")
LABELS = {"Kernel": "Kernel quirks", "Aura": "Aura", "Mesa": "Mesa userspace",
          "DT": "Device tree", "Disabled": "Disabled devices"}


def repository(kind, path):
    if kind in ("Mesa", "Mesa verify"):
        return "mesa"
    return "aura" if path.startswith(("src/", "rust/")) else "linux"


def outside(board):
    return sum(board.score(k) for k in OUTSIDE)


def summary(boards):
    non_dt = sum(map(outside, boards.values()))
    dt = sum(b.score() for b in boards.values()) - non_dt
    return (f"**Outside DT · {non_dt}** board-specific code targets. "
            f"**Device tree · {dt}** inconsistencies including disabled devices. "
            "[Burn-down history](wall_of_shame_history.json)")


def snapshot(boards, commits, day):
    counts = {k: sum(b.score(k) for b in boards.values()) for k in LABELS
              if k != "Mesa" or "mesa" in commits}
    total = sum(counts.values())
    non_dt = sum(counts.get(k, 0) for k in OUTSIDE)
    ranked = sorted(boards.values(), key=lambda b: (-b.score(), b.id))
    return {
        "date": day.isoformat(),
        "total_targets": total,
        "non_dt_targets": non_dt,
        "dt_targets": total - non_dt,
        "boards_audited": len(boards),
        "boards_clean": sum(b.score() == 0 for b in ranked),
        "by_subsystem": counts,
        "top_boards": [{"board": b.id.upper(), "total": b.score(), "non_dt": outside(b)}
                       for b in ranked[:12] if b.score()],
        "by_board": {b.id: [b.score(), outside(b)] for b in ranked},
        "source_commits": commits,
    }


def history_with(path, current):
    history = json.loads(path.read_text()) if path.exists() else []
    if not isinstance(history, list):
        raise ValueError("Expected a JSON array of board audit snapshots")
    if history:
        previous = history[-1]
        if date.fromisoformat(current["date"]) < date.fromisoformat(previous["date"]):
            raise ValueError("Cannot append a board audit before the last snapshot")
        # Source-only churn and repeated scans must not create progress points.
        if previous["source_commits"].keys() - current["source_commits"].keys():
            raise ValueError("Missing a previously audited source. Include its checkout or use separate history.")
        same_subsystems = Counter(previous["by_subsystem"]) == Counter(current["by_subsystem"])
        if same_subsystems and previous["by_board"] == current["by_board"]:
            return history, False
    history.append(current)
    return history, True


def save_history(path, history):
    tmp = path.with_suffix(".json.tmp")
    tmp.write_text(json.dumps(history, indent=2) + "\n")
    tmp.replace(path)


def delta(history, changed):
    current = history[-1]["total_targets"]
    baseline = history[0]["total_targets"]
    previous = history[-2]["total_targets"] if changed and len(history) > 1 else current

    def difference(start):
        return f"{current - start:+d}" if current != start else "0"

    return f"{difference(baseline)} vs baseline · {difference(previous)} vs previous run"


def trend(history):
    days = [date.fromisoformat(row["date"]).toordinal() for row in history]
    # Spread same-day audits within their day, preserving append order.
    frequency, seen = Counter(days), Counter()
    times = []
    for day in days:
        times.append(day + seen[day] / frequency[day])
        seen[day] += 1
    peak = max(row["total_targets"] for row in history)
    ceiling = max(4, ((peak + 3) // 4) * 4)
    svg = ['<svg viewBox="0 0 510 150" role="img" aria-label="Remaining targets by audit date">']
    for i in range(5):
        y = 12 + i * 31
        svg.append(f'<path d="M38 {y}H499" stroke="var(--edge)" />'
                   f'<text x="30" y="{y+4}" text-anchor="end">{ceiling * (4-i) // 4}</text>')
    for key, label, color in (("total_targets", "Remaining", "ink"),
                              ("non_dt_targets", "Outside DT", "acid"), ("dt_targets", "DT", "ice")):
        points, dots = [], []
        for row, t in zip(history, times):
            x = 269 if len(times) == 1 else 39 + 459 * (t - times[0]) / (times[-1] - times[0])
            y = 136 - 124 * row[key] / ceiling
            points.append(f"{x:.2f},{y:.2f}")
            dots.append(f'<circle cx="{x:.2f}" cy="{y:.2f}" r="4">'
                        f'<title>{escape(row["date"])} · {label} {row[key]}</title></circle>')
        svg.append(f'<g fill="var(--{color})"><polyline points="{" ".join(points)}" fill="none" '
                   f'stroke="currentColor" color="var(--{color})" stroke-width="2.5"/>{"".join(dots)}</g>')
    return "".join(svg) + "</svg>"


def rail(value, peak):
    return (f'<span class="rail" aria-hidden="true"><i style="width:{100 * value / max(1, peak):.3f}%">'
            '</i></span>')


def distribution(counts):
    return "\n".join(f'<div class="stat"><span>{escape(name)}</span>{rail(n, max(counts.values()))}'
                     f'<b>{n}</b></div>' for name, n in Counter(counts).most_common())


def category(action):
    if action.startswith(("Board ID gate", "Numeric board gate")):
        return "Board ID checks & tables"
    if action.startswith("Board-specific binding"):
        return "Board-specific bindings"
    if action.startswith("Identical "):
        return "Duplicate properties"
    if action.startswith("`") and "` uses `" in action:
        return "DT binding uses"
    return "Other findings"


def model(b):
    name = re.sub(r" M\d+(?: Pro| Max| Ultra)?| \(A12Z, 2020\)", "", b.name).replace('"', '″')
    chip = re.sub(r"-\d+c$", "", b.chip).replace("-", " ").title() or ("A12Z" if b.group == "DTK" else b.group)
    return escape(name), escape(chip)


def citations(path, lines, repo, sha):
    links = []
    for n in sorted(lines):
        url = f"{GITHUB}/{repo}/blob/{sha}/{quote(path)}#L{n}"
        label = f"{Path(path).name}:{n}" if not links else f"L{n}"
        links.append(f'<a href="{url}" title="{escape(repo + ":" + path)}:{n}">{escape(label)}</a>')
    return " ".join(links)


def details(board, commits, base):
    model_name, chip = model(board)
    tags = []
    for kind, name in LABELS.items():
        if n := board.score(kind):
            scope = "outside" if kind in OUTSIDE else "dt"
            tags.append(f'<span class="{scope}">{name} <b>{n}</b></span>')
    grouped = defaultdict(list)
    for (kind, path, action), lines in sorted(board.items.items()):
        if kind in LABELS:
            repo = repository(kind, path)
            grouped[kind, action].append(citations(path, lines, repo, commits[repo]))
    findings = []
    for (kind, action), sources in grouped.items():
        scope = "outside" if kind in OUTSIDE else "dt"
        label = kind + (f" ×{len(sources)}" if len(sources) > 1 else "")
        text = re.sub(r"`([^`]+)`", r"<code>\1</code>", escape(action))
        findings.append(f'<div class="finding {scope}"><b>{label}</b><div>{text}</div>'
                        f'<div>{" · ".join(sources)}</div></div>')
    key, n = escape(board.id), board.score()
    if not n:
        findings.append("<p>No scored matches in this snapshot. Check the validation record for hardware support.</p>")
    rows = "\n".join(findings)
    return f"""<details id="{key}" data-n="{n}" data-outside="{outside(board)}">
<summary><b>{key.upper()}</b><span class="model">{model_name}</span>
<span class="soc">{chip} <small>{escape(board.soc)}</small></span>
<span class="tags">{''.join(tags)}</span><strong aria-label="{n} targets">{n}</strong></summary>
<div class="inside"><div class="links">
<a href="{base}/Boards/{key}.md">Hardware &amp; validation ↗</a>
<a href="{base}/WALL_OF_SHAME.md#{key}">Full checklist · {len(board.items)-n} unscored ↗</a>
<span>{escape(board.detail().replace('**', ''))}</span></div>
{rows}
</div></details>"""


def render(boards, current, history, changed, revision):
    base = f"{GITHUB}/hardware-validation/blob/{revision}"
    commits = current["source_commits"]
    ranked = sorted(boards.values(), key=lambda b: (-b.score(), b.id))
    top = ranked[0]
    scale = max(4, ((top.score() + 3) // 4) * 4)
    ranking = []
    groups = defaultdict(list)
    for b in ranked:
        groups["A12Z" if b.group == "DTK" else b.group].append(b)
        if b.score() and len(ranking) < 12:
            name, chip = model(b)
            ranking.append(f'<a class="row" href="#{escape(b.id)}"><b>{escape(b.id.upper())}</b>'
                           f'<span>{name}</span><span>{chip}</span>{rail(b.score(), scale)}'
                           f'<strong>{b.score()}</strong><span aria-hidden="true">↘</span></a>')
    buttons, sections = [], []
    for family in sorted(groups, key=lambda f: (not f.startswith("M"), f == "A12Z", f)):
        label = escape(family)
        buttons.append(f'<button aria-pressed="false">{label}</button>')
        rows = "\n".join(details(b, commits, base) for b in groups[family])
        sections.append(f'<section class="family" data-family="{label}"><h3>{label} <span></span></h3>'
                        f'{rows}</section>')
    findings = Counter(category(a) for b in ranked for k, _, a in b.items if k in LABELS)
    counts = {LABELS[k]: n for k, n in current["by_subsystem"].items()}
    sources = " ".join(f'<a href="{GITHUB}/{repo}/tree/{sha}">{repo.title()} {sha[:8]} ↗</a>'
                       for repo, sha in commits.items())
    baseline, total = history[0]["total_targets"], current["total_targets"]
    fixed = max(0, baseline - total)
    percent = 100 * fixed / max(1, baseline)
    clean = current["boards_clean"]
    dates = [history[0]["date"], history[-1]["date"]] if len(history) > 1 else [history[0]["date"]]
    template = Template(Path(__file__).with_name("board_dashboard.html").read_text())
    return template.substitute(
        total=total, boards=len(boards), clean=clean, affected=len(boards)-clean,
        day=current["date"], baseline=baseline, fixed=fixed, percent=f"{percent:.1f}".removesuffix(".0"),
        delta=delta(history, changed), trend=trend(history),
        dates="".join(f"<time>{escape(d)}</time>" for d in dates),
        outside=current["non_dt_targets"], dt=current["dt_targets"],
        top=escape(top.id), top_name=escape(top.id.upper()) if total else "None",
        top_count=top.score(), top_model=" · ".join(model(top)) if total else "All boards clear",
        top_total=sum(b.score() for b in ranked[:12]), ranking_title=f"Top {len(ranking)} worst boards" if ranking else "No remaining targets",
        ticks="".join(f"<i>{scale*i//4}</i>" for i in range(5)), ranking="\n".join(ranking),
        subsystems=distribution(counts), findings=distribution(findings),
        checks=round(100 * findings["Board ID checks & tables"] / max(1, total)),
        filters="".join(buttons), sections="\n".join(sections), base=base, sources=sources)

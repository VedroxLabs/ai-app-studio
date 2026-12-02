#!/usr/bin/env python3
"""Originality check: compare a concept against our own portfolio and the store.

    python3 scripts/similarity_check.py apps/<slug>/concept.md \
        --registry studio/registry/concepts.csv \
        --competitors apps/<slug>/research/competitors.csv

    # optional icon check (needs: pip install pillow imagehash)
    python3 scripts/similarity_check.py --icons apps/<slug>/store/icon-512.png

Text similarity is the cosine of word unigram+bigram counts after stop-word
removal (stdlib only, free, deterministic). It is a screening signal, not a
verdict. The uniqueness-auditor agent makes the final call.

Exit codes: 0 = PASS, 1 = REVIEW (manual judgement needed), 2 = BLOCK.
"""

from __future__ import annotations

import argparse
import csv
import json
import math
import re
import sys
from collections import Counter
from difflib import SequenceMatcher
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

# Thresholds, mirrored in checklists/originality-scorecard.md.
OWN_BLOCK, OWN_REVIEW = 0.45, 0.30
STORE_BLOCK, STORE_REVIEW = 0.60, 0.40
NAME_BLOCK = 0.85  # near-identical names (SequenceMatcher ratio)
ICON_MIN_DISTANCE = 12  # 64-bit pHash Hamming distance

CONCEPT_SECTIONS = ("pitch", "gap", "differentiator", "one-line")

STOP = set(
    """a an and are as at be but by can do does for from has have how i if in into is it its
    just more most no not of on or our so than that the their them then there these they this
    to too up us was we what when where which while who why will with you your app apps
    application mobile android free best new simple easy""".split()
)


def tokens(text: str) -> list[str]:
    words = re.findall(r"[a-z0-9]+", text.lower())
    return [w for w in words if w not in STOP and len(w) > 1]


def features(text: str) -> Counter:
    t = tokens(text)
    return Counter(t) + Counter(f"{a}_{b}" for a, b in zip(t, t[1:]))


def cosine(a: Counter, b: Counter) -> float:
    if not a or not b:
        return 0.0
    dot = sum(v * b.get(k, 0) for k, v in a.items())
    na = math.sqrt(sum(v * v for v in a.values()))
    nb = math.sqrt(sum(v * v for v in b.values()))
    return dot / (na * nb)


def name_ratio(a: str, b: str) -> float:
    a, b = a.lower().strip(), b.lower().strip()
    return SequenceMatcher(None, a, b).ratio() if a and b else 0.0


def parse_concept(path: Path) -> tuple[str, str, str]:
    """Returns (slug, name, distinctive_text) from a concept brief."""
    text = path.read_text()
    title = re.search(r"^#\s+Concept brief:\s*(.+)$", text, re.M)
    name = title.group(1).strip() if title else path.parent.name
    slug_m = re.search(r"\*\*Slug:\*\*\s*`([^`]+)`", text)
    slug = slug_m.group(1) if slug_m else path.parent.name
    keep: list[str] = [name]
    for section in re.split(r"^##\s+", text, flags=re.M)[1:]:
        heading, _, body = section.partition("\n")
        if any(k in heading.lower() for k in CONCEPT_SECTIONS):
            keep.append(re.sub(r"\{\{.*?\}\}", " ", body))
    return slug, name, "\n".join(keep)


def load_csv(path: Path | None) -> list[dict]:
    if not path or not path.exists():
        return []
    with path.open(newline="") as f:
        return list(csv.DictReader(f))


def compare(slug: str, name: str, text: str, registry: list[dict], competitors: list[dict]) -> dict:
    me = features(text)
    own = []
    for r in registry:
        if r.get("slug") == slug or r.get("status") == "rejected":
            continue
        other = " ".join(r.get(k, "") for k in ("name", "pitch", "keywords", "differentiator"))
        own.append({
            "slug": r.get("slug", ""), "name": r.get("name", ""),
            "text": round(cosine(me, features(other)), 3),
            "name_sim": round(name_ratio(name, r.get("name", "")), 3),
        })
    store = []
    for c in competitors:
        other = " ".join(c.get(k, "") for k in ("name", "summary", "keywords"))
        store.append({
            "name": c.get("name", ""), "package": c.get("package", ""),
            "text": round(cosine(me, features(other)), 3),
            "name_sim": round(name_ratio(name, c.get("name", "")), 3),
        })
    own.sort(key=lambda x: x["text"], reverse=True)
    store.sort(key=lambda x: x["text"], reverse=True)

    reasons, verdict = [], "PASS"

    def bump(v: str, why: str) -> None:
        nonlocal verdict
        reasons.append(why)
        order = {"PASS": 0, "REVIEW": 1, "BLOCK": 2}
        if order[v] > order[verdict]:
            verdict = v

    for o in own:
        if o["text"] >= OWN_BLOCK:
            bump("BLOCK", f"text {o['text']} >= {OWN_BLOCK} vs own app {o['slug']}")
        elif o["text"] >= OWN_REVIEW:
            bump("REVIEW", f"text {o['text']} >= {OWN_REVIEW} vs own app {o['slug']}")
        if o["name_sim"] >= NAME_BLOCK:
            bump("BLOCK", f"name too close to own app {o['name']!r}")
    for s in store:
        if s["text"] >= STORE_BLOCK:
            bump("BLOCK", f"text {s['text']} >= {STORE_BLOCK} vs store app {s['name']!r}")
        elif s["text"] >= STORE_REVIEW:
            bump("REVIEW", f"text {s['text']} >= {STORE_REVIEW} vs store app {s['name']!r}")
        if s["name_sim"] >= NAME_BLOCK:
            bump("BLOCK", f"name too close to store app {s['name']!r}")

    return {"slug": slug, "name": name, "verdict": verdict, "reasons": reasons,
            "own_top": own[:5], "store_top": store[:5]}


def icon_check(icon: Path) -> dict:
    try:
        import imagehash  # type: ignore
        from PIL import Image  # type: ignore
    except ImportError:
        return {"verdict": "REVIEW", "reasons": ["imagehash/pillow not installed; compare icons manually"]}
    mine = imagehash.phash(Image.open(icon))
    results = []
    for other in sorted((ROOT / "apps").glob("*/store/icon-512.png")):
        if other.resolve() == icon.resolve():
            continue
        d = mine - imagehash.phash(Image.open(other))
        results.append({"icon": str(other.relative_to(ROOT)), "distance": int(d)})
    results.sort(key=lambda r: r["distance"])
    close = [r for r in results if r["distance"] < ICON_MIN_DISTANCE]
    return {
        "hash": str(mine),
        "verdict": "BLOCK" if close else "PASS",
        "reasons": [f"icon distance {r['distance']} < {ICON_MIN_DISTANCE} vs {r['icon']}" for r in close],
        "nearest": results[:5],
    }


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("concept", nargs="?", type=Path, help="path to apps/<slug>/concept.md")
    p.add_argument("--registry", type=Path, default=ROOT / "studio" / "registry" / "concepts.csv")
    p.add_argument("--competitors", type=Path)
    p.add_argument("--icons", type=Path, help="icon PNG to compare against apps/*/store/icon-512.png")
    p.add_argument("--json", action="store_true", help="print JSON only")
    args = p.parse_args(argv)

    if not args.concept and not args.icons:
        p.error("give a concept path and/or --icons")

    report: dict = {}
    if args.concept:
        slug, name, text = parse_concept(args.concept)
        competitors = args.competitors or (args.concept.parent / "research" / "competitors.csv")
        report = compare(slug, name, text, load_csv(args.registry), load_csv(competitors))
    if args.icons:
        icon = icon_check(args.icons)
        report["icon"] = icon
        order = {"PASS": 0, "REVIEW": 1, "BLOCK": 2}
        current = report.get("verdict", "PASS")
        if order[icon["verdict"]] > order[current]:
            report["verdict"] = icon["verdict"]
        else:
            report.setdefault("verdict", current)
        report.setdefault("reasons", []).extend(icon["reasons"])

    if args.json:
        print(json.dumps(report, indent=2))
    else:
        print(f"Verdict: {report['verdict']}")
        for r in report.get("reasons", []):
            print(f"  - {r}")
        if report.get("own_top"):
            print("Closest own apps:")
            for o in report["own_top"]:
                print(f"  {o['text']:.3f}  name {o['name_sim']:.2f}  {o['slug']} ({o['name']})")
        if report.get("store_top"):
            print("Closest store apps:")
            for s in report["store_top"]:
                print(f"  {s['text']:.3f}  name {s['name_sim']:.2f}  {s['name']}")
    return {"PASS": 0, "REVIEW": 1, "BLOCK": 2}[report["verdict"]]


if __name__ == "__main__":
    sys.exit(main())

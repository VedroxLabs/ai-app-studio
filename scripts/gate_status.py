#!/usr/bin/env python3
"""Ship decision: SHIP only if every required gate file says PASS.

    python3 scripts/gate_status.py <slug>             # ship gates
    python3 scripts/gate_status.py <slug> --precheck  # concept pre-check only

Exit code 0 = SHIP (or pre-check PASS), 1 = NO-SHIP.
Handbook matrix #2: ship/don't ship is a unanimous checklist pass.
"""

from __future__ import annotations

import argparse
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SHIP_GATES = ("qa", "compliance", "uniqueness", "legal")
# Pre-build reviews. They never count as a ship gate: `compliance-prebuild`
# PASS does not satisfy `compliance`. gate_result() reads exactly
# gates/<gate>.md, so these files are only read with --precheck.
PRECHECK_GATES = ("uniqueness-precheck",)
ADVISORY_GATES = ("compliance-prebuild",)
VERDICTS = {"PASS", "FAIL", "BLOCK"}


def read_frontmatter(path: Path) -> dict[str, str]:
    text = path.read_text()
    m = re.match(r"^---\s*\n(.*?)\n---\s*\n", text, re.S)
    if not m:
        return {}
    out = {}
    for line in m.group(1).splitlines():
        if ":" in line:
            k, _, v = line.partition(":")
            out[k.strip()] = v.strip()
    return out


def gate_result(app_dir: Path, gate: str) -> tuple[str, str]:
    path = app_dir / "gates" / f"{gate}.md"
    if not path.exists():
        return "MISSING", f"gates/{gate}.md not found"
    fm = read_frontmatter(path)
    verdict = fm.get("verdict", "").upper()
    if verdict not in VERDICTS:
        return "INVALID", f"verdict {fm.get('verdict')!r} is not one of {sorted(VERDICTS)}"
    if fm.get("app") != app_dir.name:
        return "INVALID", f"app field {fm.get('app')!r} != {app_dir.name!r}"
    return verdict, fm.get("reviewer", "")


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("slug")
    p.add_argument("--precheck", action="store_true")
    p.add_argument("--apps-dir", type=Path, default=ROOT / "apps")
    args = p.parse_args(argv)

    app_dir = args.apps_dir / args.slug
    if not app_dir.is_dir():
        print(f"error: {app_dir} not found", file=sys.stderr)
        return 1

    gates = PRECHECK_GATES if args.precheck else SHIP_GATES
    ok = True
    for gate in gates:
        verdict, note = gate_result(app_dir, gate)
        ok &= verdict == "PASS"
        print(f"  {gate:<20} {verdict:<8} {note}")
    label = ("PASS" if ok else "FAIL") if args.precheck else ("SHIP" if ok else "NO-SHIP")
    print(f"{args.slug}: {label}")
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())

#!/usr/bin/env python3
"""Repository invariants, run in CI and before every commit.

Checks:
  * every subagent has name/description/tools frontmatter and name == filename
  * gate agents that must stay independent (compliance-gate, legal-screen) lack Edit
  * every agent named in CLAUDE.md's pipeline exists, and every agent is mentioned there
  * every skill has name/description and name == folder
  * the policy checklist still has 60 numbered items
  * the concept registry has the expected header
  * gate report files have a valid verdict and matching gate name
  * no secrets / signing files / real AdMob IDs are committed
"""

from __future__ import annotations

import csv
import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
KNOWN_TOOLS = {
    "Read", "Write", "Edit", "Glob", "Grep", "Bash", "WebSearch", "WebFetch",
    "NotebookEdit", "TodoWrite", "Task", "Agent",
}
NO_EDIT_AGENTS = {"compliance-gate", "legal-screen"}
REGISTRY_HEADER = [
    "slug", "name", "kind", "category", "status", "pitch", "keywords",
    "differentiator", "palette", "icon_hash", "created", "notes",
]
REGISTRY_STATUSES = {
    "proposed", "approved", "in-build", "shipped-ready", "ready-to-publish",
    "live", "killed", "rejected",
}
# Ship gates (scripts/gate_status.py SHIP_GATES) plus advisory pre-checks.
# `uniqueness-precheck` and `compliance-prebuild` are pre-build reviews: they
# use the same frontmatter but are never counted as the ship gate of the same
# name (gate_status.py reads exactly gates/<gate>.md).
SHIP_GATE_FILES = {"qa", "compliance", "uniqueness", "legal"}
PRECHECK_GATE_FILES = {"uniqueness-precheck", "compliance-prebuild"}
GATE_FILES = SHIP_GATE_FILES | PRECHECK_GATE_FILES
FORBIDDEN_NAMES = re.compile(
    r"(google-services\.json|GoogleService-Info\.plist|key\.properties$|"
    r"play-service-account.*\.json$|\.env$|"
    # Private keys and keystores (Host Folio spec: *.hfkey backup keys too).
    r"\.(jks|keystore|p12|pem|hfkey)$)",
    re.IGNORECASE,
)
ADMOB_ID = re.compile(r"ca-app-pub-(\d{16})[~/]\d{10}")
TEST_PUBLISHER = "3940256099942544"

errors: list[str] = []


def err(msg: str) -> None:
    errors.append(msg)


def frontmatter(path: Path) -> dict[str, str]:
    m = re.match(r"^---\s*\n(.*?)\n---\s*\n", path.read_text(), re.S)
    if not m:
        return {}
    out = {}
    for line in m.group(1).splitlines():
        if ":" in line and not line.startswith(" "):
            k, _, v = line.partition(":")
            out[k.strip()] = v.strip()
    return out


def check_agents() -> set[str]:
    names = set()
    for f in sorted((ROOT / ".claude" / "agents").glob("*.md")):
        fm = frontmatter(f)
        for key in ("name", "description", "tools"):
            if not fm.get(key):
                err(f"{f.relative_to(ROOT)}: missing frontmatter '{key}'")
        name = fm.get("name", "")
        names.add(name)
        if name != f.stem:
            err(f"{f.relative_to(ROOT)}: name {name!r} != filename {f.stem!r}")
        tools = {t.strip() for t in fm.get("tools", "").split(",") if t.strip()}
        unknown = tools - KNOWN_TOOLS
        if unknown:
            err(f"{f.relative_to(ROOT)}: unknown tools {sorted(unknown)}")
        if name in NO_EDIT_AGENTS and "Edit" in tools:
            err(f"{f.relative_to(ROOT)}: gate agent must not have Edit (independence)")
    if len(names) != 11:
        err(f"expected 11 subagents (+ Orchestrator = 12), found {len(names)}")
    return names


def check_claude_md(agents: set[str]) -> None:
    text = (ROOT / "CLAUDE.md").read_text()
    for a in agents:
        if f"`{a}`" not in text:
            err(f"CLAUDE.md does not mention agent `{a}`")
    referenced = set(re.findall(r"^\| [^|]+ \| `([a-z-]+)`", text, re.M))
    for a in referenced - agents:
        err(f"CLAUDE.md references unknown agent `{a}`")


def check_skills() -> None:
    for f in sorted((ROOT / ".claude" / "skills").glob("*/SKILL.md")):
        fm = frontmatter(f)
        if fm.get("name") != f.parent.name:
            err(f"{f.relative_to(ROOT)}: name {fm.get('name')!r} != folder {f.parent.name!r}")
        if not fm.get("description"):
            err(f"{f.relative_to(ROOT)}: missing description")


def check_checklist() -> None:
    text = (ROOT / "checklists" / "pre-submission-policy.md").read_text()
    nums = [int(n) for n in re.findall(r"^(\d+)\. \[", text, re.M)]
    if nums != list(range(1, 61)):
        err(f"pre-submission-policy.md must number items 1..60 (found {len(nums)})")


def check_registry() -> None:
    with (ROOT / "studio" / "registry" / "concepts.csv").open(newline="") as f:
        reader = csv.DictReader(f)
        if reader.fieldnames != REGISTRY_HEADER:
            err(f"concepts.csv header must be {','.join(REGISTRY_HEADER)}")
            return
        seen = set()
        for i, row in enumerate(reader, start=2):
            if row["slug"] in seen:
                err(f"concepts.csv:{i}: duplicate slug {row['slug']}")
            seen.add(row["slug"])
            if row["status"] not in REGISTRY_STATUSES:
                err(f"concepts.csv:{i}: bad status {row['status']!r}")


def check_gate_reports() -> None:
    for f in sorted((ROOT / "apps").glob("*/gates/*.md")):
        if f.stem not in GATE_FILES:
            err(f"{f.relative_to(ROOT)}: unexpected gate file name")
            continue
        fm = frontmatter(f)
        if fm.get("gate") != f.stem:
            err(f"{f.relative_to(ROOT)}: gate field {fm.get('gate')!r} != {f.stem!r}")
        if fm.get("verdict", "").upper() not in {"PASS", "FAIL", "BLOCK"}:
            err(f"{f.relative_to(ROOT)}: verdict must be PASS, FAIL or BLOCK")
        if fm.get("app") != f.parent.parent.name:
            err(f"{f.relative_to(ROOT)}: app field must be {f.parent.parent.name!r}")


def tracked_files() -> list[Path]:
    try:
        out = subprocess.run(["git", "ls-files", "-z"], cwd=ROOT, capture_output=True, check=True)
        return [ROOT / p for p in out.stdout.decode().split("\0") if p]
    except (subprocess.CalledProcessError, FileNotFoundError):
        return [p for p in ROOT.rglob("*") if p.is_file() and ".git" not in p.parts]


def check_secrets() -> None:
    for p in tracked_files():
        rel = p.relative_to(ROOT)
        if FORBIDDEN_NAMES.search(str(rel)):
            err(f"{rel}: secret/signing file must not be committed")
            continue
        if p.suffix not in {".dart", ".xml", ".kts", ".gradle", ".yaml", ".yml", ".json", ".md", ".properties", ".py"}:
            continue
        try:
            text = p.read_text(errors="ignore")
        except OSError:
            continue
        for m in ADMOB_ID.finditer(text):
            if m.group(1) != TEST_PUBLISHER:
                err(f"{rel}: real AdMob ID {m.group(0)} committed; use --dart-define / CI secrets")


def main() -> int:
    agents = check_agents()
    check_claude_md(agents)
    check_skills()
    check_checklist()
    check_registry()
    check_gate_reports()
    check_secrets()
    if errors:
        print("Repository validation FAILED:")
        for e in errors:
            print(f"  - {e}")
        return 1
    print("Repository validation passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

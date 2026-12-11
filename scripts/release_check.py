#!/usr/bin/env python3
"""Release guard: fail a release build that would ship placeholders.

Run it in CI right before `flutter build appbundle --release`, with the same
environment the build gets (values come from CI secrets / dispatch inputs):

    PRIVACY_POLICY_URL       public https policy URL, not example.com
    ADMOB_APP_ID             real AdMob App ID (ca-app-pub-<16 digits>~<10 digits>)
    ADMOB_BANNER_ID          real unit IDs (ca-app-pub-<16 digits>/<10 digits>)
    ADMOB_INTERSTITIAL_ID
    ADMOB_REWARDED_ID        only required with --units including "rewarded";
                             checked whenever it is set

Usage:
    python3 scripts/release_check.py <slug> [--units banner,interstitial]
    python3 scripts/release_check.py --app-dir path/to/flutter/app
    python3 scripts/release_check.py <slug> --units none   # ads-free app

Checks (all must pass, exit 1 otherwise):
  1. PRIVACY_POLICY_URL is set, https, and not a placeholder host.
  2. ADMOB_APP_ID is set, well-formed, and not Google's test publisher.
  3. Every required ad unit ID is set, well-formed, and not a test ID.
  With --units none (ads-free app on studio_base) checks 2 and 3 are
  replaced by: pubspec.lock contains no ads/consent SDK (HF-1), and no
  ADMOB_* value is set for the build.
  4. android/app/build.gradle(.kts) signs the release build type with a
     signingConfig other than "debug", and no keystore is inside the app.

Values are never printed, so secrets cannot leak into CI logs.
Compliance: apps/shaping-steps/gates/compliance.md defect 4 (RP-1, RP-3, RP-4).
"""

from __future__ import annotations

import argparse
import os
import re
import sys
from pathlib import Path
from urllib.parse import urlparse

ROOT = Path(__file__).resolve().parent.parent
TEST_PUBLISHER = "3940256099942544"
APP_ID_RE = re.compile(r"^ca-app-pub-(\d{16})~\d{10}$")
UNIT_ID_RE = re.compile(r"^ca-app-pub-(\d{16})/\d{10}$")
UNIT_ENV = {
    "banner": "ADMOB_BANNER_ID",
    "interstitial": "ADMOB_INTERSTITIAL_ID",
    "rewarded": "ADMOB_REWARDED_ID",
}
# Must not be in an ads-free app's pubspec.lock (host-folio compliance-prebuild HF-1).
ADS_PACKAGES = ("studio_core", "google_mobile_ads", "user_messaging_platform", "webview_flutter_android")
PLACEHOLDER_HOSTS = ("example.com", "example.org", "example.net", "localhost", "127.0.0.1")


def check_privacy_url(value: str | None) -> list[str]:
    if not value or not value.strip():
        return ["PRIVACY_POLICY_URL is not set (the app would ship https://example.com/privacy)"]
    value = value.strip()
    if "{{" in value or "}}" in value:
        return ["PRIVACY_POLICY_URL still contains a {{template}} placeholder"]
    url = urlparse(value)
    if url.scheme != "https" or not url.hostname:
        return ["PRIVACY_POLICY_URL must be an absolute https:// URL"]
    host = url.hostname.lower()
    if any(host == h or host.endswith("." + h) for h in PLACEHOLDER_HOSTS):
        return [f"PRIVACY_POLICY_URL points at placeholder host {host}"]
    return []


def _check_admob(name: str, value: str | None, pattern: re.Pattern[str], kind: str) -> list[str]:
    if not value or not value.strip():
        return [f"{name} is not set (the build would fall back to Google's test {kind})"]
    m = pattern.match(value.strip())
    if not m:
        return [f"{name} is not a well-formed AdMob {kind}"]
    if m.group(1) == TEST_PUBLISHER:
        return [f"{name} is a Google test {kind}"]
    return []


def check_app_id(value: str | None) -> list[str]:
    return _check_admob("ADMOB_APP_ID", value, APP_ID_RE, "App ID")


def check_unit_ids(env: dict[str, str], units: list[str]) -> list[str]:
    errors: list[str] = []
    for unit in units:
        if unit not in UNIT_ENV:
            errors.append(f"unknown ad unit '{unit}' (known: {', '.join(UNIT_ENV)})")
            continue
        errors += _check_admob(UNIT_ENV[unit], env.get(UNIT_ENV[unit]), UNIT_ID_RE, "ad unit ID")
    # An optional unit that is set must still be real.
    for unit, name in UNIT_ENV.items():
        if unit not in units and env.get(name, "").strip():
            errors += _check_admob(name, env.get(name), UNIT_ID_RE, "ad unit ID")
    return errors


def check_no_ads(app_dir: Path, env: dict[str, str]) -> list[str]:
    errors: list[str] = []
    lock = app_dir / "pubspec.lock"
    if not lock.exists():
        errors.append("pubspec.lock not found; run flutter pub get before the release guard")
    else:
        text = lock.read_text()
        for pkg in ADS_PACKAGES:
            if re.search(rf"^  {re.escape(pkg)}:", text, re.M):
                errors.append(f"ads-free app has {pkg} in pubspec.lock (depend on studio_base only)")
    for name in ("ADMOB_APP_ID", *UNIT_ENV.values()):
        if env.get(name, "").strip():
            errors.append(f"{name} is set for an ads-free app")
    return errors


def _release_block(gradle: str) -> str | None:
    """Return the body of buildTypes { release { ... } }, brace-matched."""
    bt = re.search(r"\bbuildTypes\s*\{", gradle)
    if not bt:
        return None
    rel = re.compile(r"\b(?:release|getByName\(\s*\"release\"\s*\))\s*\{").search(gradle, bt.end())
    if not rel:
        return None
    depth, i = 1, rel.end()
    while i < len(gradle) and depth:
        depth += {"{": 1, "}": -1}.get(gradle[i], 0)
        i += 1
    return gradle[rel.end():i - 1]


def _strip_comments(text: str) -> str:
    text = re.sub(r"/\*.*?\*/", "", text, flags=re.S)
    return re.sub(r"//[^\n]*", "", text)


def check_signing(app_dir: Path) -> list[str]:
    android_app = app_dir / "android" / "app"
    gradle_file = next(
        (p for p in (android_app / "build.gradle.kts", android_app / "build.gradle") if p.exists()),
        None,
    )
    if gradle_file is None:
        return [f"no android/app/build.gradle(.kts) under {app_dir}"]
    errors: list[str] = []
    gradle = _strip_comments(gradle_file.read_text())
    block = _release_block(gradle)
    if block is None:
        errors.append(f"{gradle_file.name}: no release build type found")
    else:
        sc = re.search(r"signingConfig\s*=?\s*([^\n]+)", block)
        if not sc:
            errors.append(f"{gradle_file.name}: release build type has no signingConfig")
        elif re.search(r"getByName\(\s*\"debug\"\s*\)|signingConfigs\.debug\b|\"debug\"", sc.group(1)):
            errors.append(
                f"{gradle_file.name}: release is signed with the debug key; "
                "add an upload-key signingConfig that reads from CI secrets"
            )
    for p in app_dir.rglob("*"):
        if p.is_file() and p.suffix in {".jks", ".keystore"} and "build" not in p.relative_to(app_dir).parts:
            errors.append(f"keystore inside the app tree: {p.relative_to(app_dir)}")
    return errors


def run_checks(app_dir: Path, env: dict[str, str], units: list[str]) -> list[str]:
    if units == ["none"]:
        return (
            check_privacy_url(env.get("PRIVACY_POLICY_URL"))
            + check_no_ads(app_dir, env)
            + check_signing(app_dir)
        )
    return (
        check_privacy_url(env.get("PRIVACY_POLICY_URL"))
        + check_app_id(env.get("ADMOB_APP_ID"))
        + check_unit_ids(env, units)
        + check_signing(app_dir)
    )


def main(argv: list[str] | None = None) -> int:
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("slug", nargs="?", help="app slug (uses apps/<slug>/app)")
    ap.add_argument("--app-dir", type=Path, help="Flutter app directory (overrides slug)")
    ap.add_argument(
        "--units", default="banner,interstitial",
        help="comma-separated ad units the app uses (default: banner,interstitial); "
             "'none' for an ads-free app",
    )
    args = ap.parse_args(argv)
    if args.app_dir is None and not args.slug:
        ap.error("give a slug or --app-dir")
    app_dir = args.app_dir or ROOT / "apps" / args.slug / "app"
    if not app_dir.is_dir():
        print(f"release_check: {app_dir} not found", file=sys.stderr)
        return 2
    units = [u.strip() for u in args.units.split(",") if u.strip()]
    errors = run_checks(app_dir, dict(os.environ), units)
    if errors:
        print(f"Release guard FAILED for {app_dir.name if args.app_dir else args.slug}:")
        for e in errors:
            print(f"  - {e}")
        return 1
    print("Release guard passed.")
    return 0


if __name__ == "__main__":
    sys.exit(main())

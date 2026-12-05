#!/usr/bin/env python3
"""Scaffold a new studio app or game from a starter.

    python3 scripts/new_app.py my-app --name "My App" --kind app
    python3 scripts/new_app.py my-game --name "My Game" --kind game
    python3 scripts/new_app.py my-paid --name "My Paid" --kind app --no-ads

What it does:
  1. Creates apps/<slug>/ with gates/, handoffs/, research/, store/ and ASSETS.md.
  2. Copies the starter into apps/<slug>/app, renames the Dart package and
     fixes the relative path to packages/studio_core (or packages/studio_base
     for --no-ads).
  3. Runs `flutter create --platforms=android` to generate the Android project
     (skip with --skip-flutter).
  4. Injects the AdMob App ID placeholder into AndroidManifest.xml. It defaults
     to Google's public TEST App ID and is overridable via the ADMOB_APP_ID env
     var at build time. Without it the ads SDK crashes on launch.
     Also sets `lint { checkReleaseBuilds = false }` in android/app: release
     builds otherwise fail in `:webview_flutter_android:lintVitalAnalyzeRelease`
     (a lint crash on AndroidWebkitLibrary.g.kt; webview_flutter_android comes
     in via google_mobile_ads). See LINT_MARKER below.
     With --no-ads (paid / ads-free apps, starter/flutter_app_noads) step 4
     is replaced: no AdMob App ID and no lint workaround (no webview plugin),
     and the main manifest gets `tools:node="remove"` for INTERNET,
     ACCESS_NETWORK_STATE and AD_ID so no library can merge them into the
     release build (host-folio compliance-prebuild HF-1/HF-2). Debug builds
     keep Flutter's own INTERNET from src/debug (hot reload); the higher-
     priority debug manifest is not affected by the main manifest's markers.
  5. Adds a `proposed` row to studio/registry/concepts.csv if one is missing.

Use --out <dir> to scaffold only the Flutter project somewhere else (CI does
this to test the starters).
"""

from __future__ import annotations

import argparse
import csv
import datetime as dt
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
STARTERS = {"app": ROOT / "starter" / "flutter_app", "game": ROOT / "starter" / "flame_game"}
STARTER_PACKAGES = {"app": "studio_app", "game": "studio_game"}
NOADS_STARTER = ROOT / "starter" / "flutter_app_noads"
NOADS_PACKAGE = "studio_app_noads"
CORE = ROOT / "packages" / "studio_core"
BASE = ROOT / "packages" / "studio_base"
# Permissions an ads-free, network-free app must never merge (HF-2).
NOADS_REMOVED_PERMISSIONS = (
    "android.permission.INTERNET",
    "android.permission.ACCESS_NETWORK_STATE",
    "com.google.android.gms.permission.AD_ID",
)
NOADS_MARKER = "studio: ads-free, network-free build"
REGISTRY = ROOT / "studio" / "registry" / "concepts.csv"
ORG = "com.vedroxlabs"
TEST_ADMOB_APP_ID = "ca-app-pub-3940256099942544~3347511713"
# Release-build lint workaround (2026-12-02). `flutter build apk/appbundle
# --release` runs AGP's lintVital, which analyses the webview_flutter_android
# plugin module and crashes inside lint itself ("Unexpected failure during lint
# analysis of AndroidWebkitLibrary.g.kt (this is a bug in lint)"). Seen with
# webview_flutter_android 4.14.1 (latest on pub.dev), AGP 9.3.1. No fixed
# plugin version exists to pin. Trade-off: release builds skip lintVital's fatal
# checks for our own thin Android module too (MainActivity + manifest); Dart code
# is still covered by `flutter analyze`. Remove once lint/the plugin is fixed.
LINT_MARKER = "studio: release lintVital workaround"
LINT_BLOCK_KTS = (
    "\n    // " + LINT_MARKER + " (see scripts/new_app.py LINT_MARKER).\n"
    "    lint {\n        checkReleaseBuilds = false\n    }\n"
)
LINT_BLOCK_GROOVY = (
    "\n    // " + LINT_MARKER + " (see scripts/new_app.py LINT_MARKER).\n"
    "    lint {\n        checkReleaseBuilds false\n    }\n"
)
SLUG_RE = re.compile(r"^[a-z][a-z0-9-]{2,39}$")
COPY_IGNORE = shutil.ignore_patterns(
    "build", ".dart_tool", "pubspec.lock", ".flutter-plugins*", "android", "ios", "*.iml"
)


def die(msg: str) -> None:
    print(f"error: {msg}", file=sys.stderr)
    sys.exit(1)


def dart_package(slug: str) -> str:
    return slug.replace("-", "_")


def starter_for(kind: str, no_ads: bool) -> tuple[Path, str]:
    if no_ads:
        if kind != "app":
            die("--no-ads is only available for --kind app")
        return NOADS_STARTER, NOADS_PACKAGE
    return STARTERS[kind], STARTER_PACKAGES[kind]


def copy_starter(kind: str, dest: Path, slug: str, name: str, no_ads: bool = False) -> None:
    if dest.exists() and any(dest.iterdir()):
        die(f"{dest} already exists and is not empty")
    starter, old_pkg = starter_for(kind, no_ads)
    shutil.copytree(starter, dest, ignore=COPY_IGNORE, dirs_exist_ok=True)

    new_pkg = dart_package(slug)
    core_rel = os.path.relpath(CORE, dest).replace(os.sep, "/")
    base_rel = os.path.relpath(BASE, dest).replace(os.sep, "/")

    pubspec = dest / "pubspec.yaml"
    text = pubspec.read_text()
    text = re.sub(rf"^name: {old_pkg}$", f"name: {new_pkg}", text, flags=re.M)
    text = re.sub(r"^description: .*$", f"description: {name}", text, count=1, flags=re.M)
    text = re.sub(r"(studio_core:\s*\n\s*path:\s*).*", rf"\g<1>{core_rel}", text)
    text = re.sub(r"(studio_base:\s*\n\s*path:\s*).*", rf"\g<1>{base_rel}", text)
    pubspec.write_text(text)

    for dart in dest.rglob("*.dart"):
        src = dart.read_text()
        new = src.replace(f"package:{old_pkg}/", f"package:{new_pkg}/")
        new = re.sub(
            r"(static const String appName = )'[^']*';",
            lambda m: m.group(1) + "'" + name.replace("'", "\\'") + "';",
            new,
        )
        if new != src:
            dart.write_text(new)


def flutter_create(dest: Path, slug: str) -> None:
    flutter = shutil.which("flutter")
    if not flutter:
        die("flutter not found on PATH (use --skip-flutter to only copy files)")
    had_widget_test = (dest / "test" / "widget_test.dart").exists()
    subprocess.run(
        [flutter, "create", "--platforms=android", "--org", ORG,
         "--project-name", dart_package(slug), "."],
        cwd=dest, check=True,
    )
    # flutter create adds a counter-app test that doesn't compile against our code.
    if not had_widget_test:
        (dest / "test" / "widget_test.dart").unlink(missing_ok=True)


def add_lint_workaround(gradle_text: str, kts: bool) -> str:
    """Insert the release lintVital workaround into android { } once."""
    if LINT_MARKER in gradle_text:
        return gradle_text
    block = LINT_BLOCK_KTS if kts else LINT_BLOCK_GROOVY
    out, n = re.subn(r"(^android\s*\{[^\n]*\n)", lambda m: m.group(1) + block.lstrip("\n"),
                     gradle_text, count=1, flags=re.M)
    if n != 1:
        die("could not find android { in the app Gradle file")
    return out


def remove_network_permissions(manifest_text: str) -> str:
    """Ads-free apps: forbid INTERNET / ACCESS_NETWORK_STATE / AD_ID from any
    library in the merged (release) manifest. Idempotent."""
    if NOADS_MARKER in manifest_text:
        return manifest_text
    text = manifest_text
    if "xmlns:tools=" not in text:
        text, n = re.subn(r"<manifest\b", '<manifest xmlns:tools="http://schemas.android.com/tools"',
                          text, count=1)
        if n != 1:
            die("could not find <manifest> in AndroidManifest.xml")
    lines = "".join(
        f'\n    <uses-permission android:name="{perm}" tools:node="remove"/>'
        for perm in NOADS_REMOVED_PERMISSIONS
    )
    block = (
        f"\n    <!-- {NOADS_MARKER} (see scripts/new_app.py NOADS_MARKER): no library may"
        " merge these. Compliance: host-folio compliance-prebuild HF-2. -->" + lines
    )
    text, n = re.subn(r"(<manifest\b[^>]*>)", lambda m: m.group(1) + block, text, count=1)
    if n != 1:
        die("could not find <manifest> in AndroidManifest.xml")
    return text


def patch_android(dest: Path, name: str, no_ads: bool = False) -> None:
    manifest = dest / "android" / "app" / "src" / "main" / "AndroidManifest.xml"
    if not manifest.exists():
        die(f"{manifest} not found; did flutter create run?")
    text = manifest.read_text()
    text = re.sub(r'android:label="[^"]*"', f'android:label="{name}"', text, count=1)
    if no_ads:
        manifest.write_text(remove_network_permissions(text))
        return
    if "com.google.android.gms.ads.APPLICATION_ID" not in text:
        meta = (
            "\n        <!-- AdMob App ID: test ID by default; real one injected from the"
            " ADMOB_APP_ID env var in release CI. -->\n"
            '        <meta-data\n'
            '            android:name="com.google.android.gms.ads.APPLICATION_ID"\n'
            '            android:value="${admobAppId}"/>'
        )
        text, n = re.subn(r"(<application\b[^>]*>)", r"\1" + meta.replace("\\", "\\\\"), text, count=1)
        if n != 1:
            die("could not find <application> in AndroidManifest.xml")
    manifest.write_text(text)

    gradle_kts = dest / "android" / "app" / "build.gradle.kts"
    gradle = dest / "android" / "app" / "build.gradle"
    if gradle_kts.exists():
        g = gradle_kts.read_text()
        if "admobAppId" not in g:
            line = (
                f'\n        manifestPlaceholders["admobAppId"] = '
                f'System.getenv("ADMOB_APP_ID") ?: "{TEST_ADMOB_APP_ID}"'
            )
            g, n = re.subn(r"(defaultConfig\s*\{)", r"\1" + line, g, count=1)
            if n != 1:
                die("could not find defaultConfig in build.gradle.kts")
        gradle_kts.write_text(add_lint_workaround(g, kts=True))
    elif gradle.exists():
        g = gradle.read_text()
        if "admobAppId" not in g:
            line = (
                f'\n        manifestPlaceholders += [admobAppId: '
                f'System.getenv("ADMOB_APP_ID") ?: "{TEST_ADMOB_APP_ID}"]'
            )
            g, n = re.subn(r"(defaultConfig\s*\{)", r"\1" + line, g, count=1)
            if n != 1:
                die("could not find defaultConfig in build.gradle")
        gradle.write_text(add_lint_workaround(g, kts=False))
    else:
        die("no android/app/build.gradle(.kts) found")


def make_app_folder(slug: str, name: str) -> Path:
    app_dir = ROOT / "apps" / slug
    for sub in ("gates", "handoffs", "research", "store"):
        (app_dir / sub).mkdir(parents=True, exist_ok=True)
        keep = app_dir / sub / ".gitkeep"
        if not any((app_dir / sub).iterdir()):
            keep.touch()
    assets = app_dir / "ASSETS.md"
    if not assets.exists():
        tpl = (ROOT / "templates" / "assets.md").read_text()
        assets.write_text(tpl.replace("{{App Name}}", name).replace("{{slug}}", slug))
    return app_dir


def ensure_registry_row(slug: str, name: str, kind: str) -> None:
    with REGISTRY.open(newline="") as f:
        reader = csv.DictReader(f)
        fields = reader.fieldnames or []
        rows = list(reader)
    if any(r["slug"] == slug for r in rows):
        return
    row = {k: "" for k in fields}
    row.update(slug=slug, name=name, kind=kind, status="proposed",
               created=dt.date.today().isoformat())
    with REGISTRY.open("a", newline="") as f:
        csv.DictWriter(f, fieldnames=fields).writerow(row)


def main(argv: list[str] | None = None) -> int:
    p = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    p.add_argument("slug", help="lowercase-kebab id, e.g. tide-timer")
    p.add_argument("--name", required=True, help="display name, e.g. 'Tide Timer'")
    p.add_argument("--kind", choices=sorted(STARTERS), required=True)
    p.add_argument("--out", type=Path, help="scaffold only the Flutter project into this dir")
    p.add_argument("--skip-flutter", action="store_true", help="don't run flutter create")
    p.add_argument("--no-ads", action="store_true",
                   help="paid / ads-free, network-free app: starter/flutter_app_noads on "
                        "packages/studio_base (no google_mobile_ads, no UMP); --kind app only")
    args = p.parse_args(argv)

    if not SLUG_RE.match(args.slug):
        die("slug must match " + SLUG_RE.pattern)
    starter_for(args.kind, args.no_ads)  # validate before touching the repo

    if args.out:
        dest = args.out.resolve()
    else:
        dest = make_app_folder(args.slug, args.name) / "app"
        ensure_registry_row(args.slug, args.name, args.kind)

    dest.mkdir(parents=True, exist_ok=True)
    copy_starter(args.kind, dest, args.slug, args.name, no_ads=args.no_ads)
    if not args.skip_flutter:
        flutter_create(dest, args.slug)
        patch_android(dest, args.name, no_ads=args.no_ads)

    label = f"{args.kind} (ads-free)" if args.no_ads else args.kind
    print(f"Scaffolded {label} '{args.name}' at {dest}")
    print(f"Package id: {ORG}.{dart_package(args.slug)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

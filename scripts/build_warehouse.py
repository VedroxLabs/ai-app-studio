#!/usr/bin/env python3
"""Build the Warehouse: a browsable web preview of every finished app.

For each app listed in studio/warehouse/catalog.json this script

1. copies the repo to a scratch folder (the repo itself is never changed),
2. turns ads and consent off in that copy's studio_core (web preview only:
   no AdMob, no UMP, no network),
3. adds the web platform to the copied app and runs `flutter build web`,
4. writes the result to <out>/apps/<slug>/ with one shared CanvasKit
   folder at <out>/canvaskit/, plus <out>/catalog.json for the catalog page.

The catalog page itself is studio/warehouse/index.html. It reads catalog.json.
Publish <out> as the "App Warehouse" Claude artifact (see studio/warehouse/README.md).
Needs Flutter (stable, the version in apps' pubspec) on PATH and Pillow for icons.

Usage:
  python3 scripts/build_warehouse.py [--out /tmp/warehouse] [slug ...]
With slugs, only those apps are rebuilt (others already in <out> are kept).
With the single slug "none", only the catalog and page are refreshed.
"""
from __future__ import annotations

import argparse
import json
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
CATALOG = ROOT / "studio" / "warehouse" / "catalog.json"
PAGE = ROOT / "studio" / "warehouse" / "index.html"

# Web-preview patch for the scratch copy of studio_core only. On the web the
# app gets a consent service that never allows ads, so GoogleAdsService is
# never initialised and every banner/interstitial/rewarded call is a no-op.
BOOTSTRAP_OLD = "        consent: const UmpConsentService(),"
BOOTSTRAP_NEW = "        consent: kIsWeb ? const _WebPreviewConsent() : const UmpConsentService(),"
BOOTSTRAP_APPEND = '''

/// Warehouse web preview: ads and consent are off.
class _WebPreviewConsent implements ConsentService {
  const _WebPreviewConsent();
  @override
  Future<void> gatherConsent() async {}
  @override
  Future<bool> canRequestAds() async => false;
  @override
  Future<bool> isPrivacyOptionsRequired() async => false;
  @override
  Future<void> showPrivacyOptions() async {}
}
'''


def run(cmd: list[str], cwd: Path) -> None:
    print("+", " ".join(cmd), f"(in {cwd})", flush=True)
    subprocess.run(cmd, cwd=cwd, check=True)


def make_scratch() -> Path:
    tmp = Path(tempfile.mkdtemp(prefix="warehouse-src-"))
    ignore = shutil.ignore_patterns(".git", "build", ".dart_tool", "android", "ios")
    shutil.copytree(ROOT, tmp / "repo", ignore=ignore)
    boot = tmp / "repo" / "packages" / "studio_core" / "lib" / "src" / "bootstrap.dart"
    src = boot.read_text()
    if BOOTSTRAP_OLD not in src:
        sys.exit("studio_core bootstrap changed: update BOOTSTRAP_OLD in build_warehouse.py")
    boot.write_text(src.replace(BOOTSTRAP_OLD, BOOTSTRAP_NEW) + BOOTSTRAP_APPEND)
    return tmp / "repo"


SHIM = ROOT / "studio" / "warehouse" / "web_shims" / "web_io_shim.dart"


def shim_storage(app: Path) -> None:
    """Web preview: files saved with dart:io go to the browser's localStorage.
    Only the scratch copy is changed."""
    pkg = re.search(r"^name:\s*(\S+)", (app / "pubspec.yaml").read_text(), re.M).group(1)
    for f in (app / "lib").rglob("*.dart"):
        src = f.read_text()
        if "import 'dart:io';" not in src or not re.search(r"\b(File|Directory)\(", src):
            continue
        shutil.copy(SHIM, app / "lib" / "web_io_shim.dart")
        src = src.replace("import 'dart:io';", f"import 'package:{pkg}/web_io_shim.dart';")
        src = src.replace("import 'package:path_provider/path_provider.dart';\n", "")
        f.write_text(src)
        print("  web storage shim:", f.relative_to(app))


def make_servable(dest: Path) -> None:
    """Artifacts serve only known file types. The web engine reads
    AssetManifest.bin.json (not .bin) and never uses the Android shaders
    (.frag) on the web; the licence text NOTICES becomes NOTICES.txt."""
    for f in list(dest.rglob("*")):
        if f.suffix in (".bin", ".frag"):
            f.unlink()
    notices = dest / "assets" / "NOTICES"
    if notices.exists():
        notices.rename(notices.with_suffix(".txt"))
        js = dest / "main.dart.js"
        code = js.read_text()
        if code.count('"NOTICES"') != 1:
            sys.exit(f"{dest.name}: expected one NOTICES reference in main.dart.js")
        js.write_text(code.replace('"NOTICES"', '"NOTICES.txt"'))


def build_app(repo: Path, slug: str, out: Path) -> None:
    app = repo / "apps" / slug / "app"
    shim_storage(app)
    run(["flutter", "create", "--platforms=web", "--no-pub", "."], app)
    run(["flutter", "pub", "get"], app)
    run(["flutter", "build", "web", "--release", "--no-web-resources-cdn",
         "--no-source-maps", "--no-wasm-dry-run"], app)
    web = app / "build" / "web"
    dest = out / "apps" / slug
    if dest.exists():
        shutil.rmtree(dest)
    shared_ck = out / "canvaskit"
    if not shared_ck.exists():
        # Only the CanvasKit builds the loader picks for the JS renderer.
        shutil.copytree(web / "canvaskit", shared_ck, ignore=shutil.ignore_patterns(
            "*.symbols", "skwasm*", "wimp*", "webparagraph"))
    shutil.copytree(web, dest, ignore=shutil.ignore_patterns(
        "canvaskit", "flutter_service_worker.js", "manifest.json", "icons", ".last_build_id",
        "*.map", "version.json"))
    # Relative paths so the build works from any sub-path of the artifact.
    html = (dest / "index.html").read_text()
    html = re.sub(r'<base href="[^"]*">', "", html)
    html = re.sub(r'<link rel="manifest"[^>]*>', "", html)
    (dest / "index.html").write_text(html)
    boot = (dest / "flutter_bootstrap.js").read_text()
    cut = boot.rfind("_flutter.loader.load(")
    if cut < 0:
        sys.exit(f"{slug}: no _flutter.loader.load in flutter_bootstrap.js")
    # No service worker; CanvasKit from the shared folder two levels up.
    boot = boot[:cut] + ('_flutter.loader.load({config: {canvasKitBaseUrl: "../../canvaskit/", '
                         'fontFallbackBaseUrl: "../../fonts/", renderer: "canvaskit"}});\n')
    (dest / "flutter_bootstrap.js").write_text(boot)
    make_servable(dest)


def open_founder_items() -> dict[str, str]:
    """Open items from studio/FOUNDER-INPUTS.md, as {"F-1": "text"}."""
    text = (ROOT / "studio" / "FOUNDER-INPUTS.md").read_text()
    open_part = text.split("## Open", 1)[-1].split("\n## Done", 1)[0]
    items = {}
    for m in re.finditer(r"^- \[ \] \*\*(F-\d+)\*\* (.+)$", open_part, flags=re.M):
        items[m.group(1)] = re.sub(r"[*`]", "", m.group(2)).strip()
    return items


# Flutter fetches fallback fonts for symbols (arrows, stars) from
# fonts.gstatic.com, which the artifact page cannot fetch. Mirror the ones the
# apps are known to use under <out>/fonts/ with the same paths. If a new app
# shows boxes instead of symbols, add the font URL its page requests here.
FALLBACK_FONTS = [
    "notosanssymbols/v47/rP2up3q65FkAtHfwd-eIS2brbDN6gxP34F9jRRCe4W3gfQ8gb_VFRkzrbQ.woff2",
    "notosanssymbols2/v25/I_uyMoGduATTei9eI8daxVHDyfisHr71-vrgfE71.woff2",
    "notosanssc/v40/k3kCo84MPvpLmixcA63oeAL7Iqp5IZJF9bmaG9_FnYkldv7JjxkkgFsFSSOPMOkySAZ73y9ViAt3acb8NexQ2w.103.woff2",
    "notosanssc/v40/k3kCo84MPvpLmixcA63oeAL7Iqp5IZJF9bmaG9_FnYkldv7JjxkkgFsFSSOPMOkySAZ73y9ViAt3acb8NexQ2w.109.woff2",
    "notosanstc/v39/-nFuOG829Oofr2wohFbTp9ifNAn722rq0MXz76Cy_C8mrWSt1KeqzFVoizG-KdWhyhvKuGOf8EUcrq3YKp7nxxk.109.woff2",
    "notosanstc/v39/-nFuOG829Oofr2wohFbTp9ifNAn722rq0MXz76Cy_C8mrWSt1KeqzFVoizG-KdWhyhvKuGOf8EUcrq3YKp7nxxk.112.woff2",
]


def mirror_fonts(out: Path) -> None:
    import urllib.request
    for rel in FALLBACK_FONTS:
        dest = out / "fonts" / rel
        if dest.exists():
            continue
        dest.parent.mkdir(parents=True, exist_ok=True)
        with urllib.request.urlopen("https://fonts.gstatic.com/s/" + rel) as r:
            dest.write_bytes(r.read())


def write_catalog(catalog: dict, out: Path) -> None:
    """catalog.json for the page: the studio catalog plus open Founder item text,
    icons and whether a web build exists for each app."""
    founder = open_founder_items()
    icons = out / "icons"
    icons.mkdir(exist_ok=True)
    for e in catalog["apps"]:
        icon = ROOT / "apps" / e["slug"] / "store" / "icon-512.png"
        if icon.exists():
            try:
                from PIL import Image
                Image.open(icon).resize((192, 192), Image.LANCZOS).save(icons / f"{e['slug']}.png", optimize=True)
            except ImportError:
                shutil.copy(icon, icons / f"{e['slug']}.png")
            e["icon"] = f"icons/{e['slug']}.png"
        # Store screenshots, small WebP copies, captioned from their file names.
        e["shots"] = []
        shot_dir = ROOT / "apps" / e["slug"] / "store" / "screenshots"
        for png in sorted(shot_dir.glob("*.png")) if shot_dir.exists() else []:
            rel = f"shots/{e['slug']}/{png.stem}.webp"
            (out / rel).parent.mkdir(parents=True, exist_ok=True)
            from PIL import Image
            im = Image.open(png).convert("RGB")
            im.thumbnail((720, 360) if im.width > im.height else (360, 720), Image.LANCZOS)
            im.save(out / rel, "WEBP", quality=80)
            caption = re.sub(r"^\d+[-_]", "", png.stem).replace("-", " ").replace("_", " ")
            e["shots"].append({"src": rel, "caption": caption[:1].upper() + caption[1:]})
        # Only items still open in FOUNDER-INPUTS.md are shown.
        e["founder"] = [{"id": i, "text": founder[i]} for i in e.get("founder", []) if i in founder]
        e["playable"] = (out / "apps" / e["slug"] / "index.html").exists()
    (out / "catalog.json").write_text(json.dumps(catalog, indent=1, ensure_ascii=False))


def main() -> None:
    ap = argparse.ArgumentParser()
    ap.add_argument("--out", default="/tmp/warehouse")
    ap.add_argument("slugs", nargs="*")
    a = ap.parse_args()
    out = Path(a.out)
    out.mkdir(parents=True, exist_ok=True)
    catalog = json.loads(CATALOG.read_text())
    wanted = a.slugs if a.slugs else [e["slug"] for e in catalog["apps"]]
    if a.slugs != ["none"]:
        repo = make_scratch()
        for slug in wanted:
            build_app(repo, slug, out)
    mirror_fonts(out)
    write_catalog(catalog, out)
    shutil.copy(PAGE, out / "index.html")
    # The file list publish_files needs, written next to <out> (not inside it).
    files = sorted(str(f.relative_to(out)) for f in out.rglob("*") if f.is_file())
    listing = out.parent / (out.name + "-files.json")
    listing.write_text(json.dumps([{"as": f, "path": str(out / f)} for f in files]))
    print(f"Warehouse built at {out}: {len(files)} files. publish_files list: {listing}")


if __name__ == "__main__":
    main()

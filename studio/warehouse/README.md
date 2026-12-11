# App Warehouse (Founder's showcase)

One Claude artifact where the Founder browses every built app and tries it in the browser:
**App Warehouse**, https://claude.ai/artifact/CdGtVWC7zEyTsGQ6TczbpD
(artifact slug `5e251798-bbb0-4f75-b0df-f8029915c392`, owner-only).

Each app is its real Flutter code built for the web. The build never changes the repo: it
works on a scratch copy where

- ads and consent are off (studio_core gets a consent service that never allows ads, so
  AdMob/UMP never start),
- files the apps save with `dart:io` go to the browser's localStorage
  (`web_shims/web_io_shim.dart`), so saving works in the preview,
- CanvasKit and symbol fonts are served from the artifact itself (no CDN),
- apps on `sqflite` get the browser build of SQLite (`sqflite_common_ffi_web`, no web worker),
- an app with 20+ asset files ships them as one `assets.pack.json` that
  `web_shims/asset_pack.js` serves to `fetch()` and to audio elements, because one artifact
  holds at most **512 files** (the whole warehouse is about 265 now),
- small web-only compile fixes live in `WEB_FIXES` in the script (scratch copy only).

Phone-only features (notifications, sharing in from other apps) do nothing in the preview.

## Files
- `catalog.json`: one entry per app: slug, name, tagline, kind, niche, pitch, status
  (`warehouse` | `testing` | `building` | `shipped-ready` | `live`), detail (one line), founder
  (open `F-` ids from `studio/FOUNDER-INPUTS.md`; closed ones drop off automatically), and the
  brief details shown beside the running app: `about` (2 sentences), `features` (4-6 bullets),
  `audience`, `ads` (where ads appear in the real app), and `"orientation": "landscape"` for
  landscape-only games (the preview then runs at 780x360 scaled into a wide frame), and
  `shots_lang` (default `en`) when the screenshots sit in per-language subfolders. Write them from the store listing and
  spec; every claim must match shipped behaviour. Store screenshots in
  `apps/<slug>/store/screenshots/*.png` are added automatically (as `shots/<slug>/*.webp`).
- `index.html`: the catalog page (reads `catalog.json`).
- `../../scripts/build_warehouse.py`: builds everything into an output folder.

## Add or update an app
1. Add or edit its entry in `catalog.json` (keep status and founder ids in step with
   `studio/registry/board.md` and `studio/FOUNDER-INPUTS.md`; bump `updated`).
2. Build only what changed, into the folder that holds the last full build (or a fresh one
   for a full rebuild, about 1.5 min per app):
   `python3 scripts/build_warehouse.py --out /home/user/warehouse-out <slug> [<slug> ...]`
   Only catalog or Founder items changed? Use the slug `none` (no Flutter build).
3. Republish with `publish_files` to the slug above (patch mode). Only the changed files are
   needed: `index.html`, `catalog.json`, `icons/<slug>.png`, `shots/<slug>/*` and everything
   under `apps/<slug>/`. A fresh full build lists every file in `<out>-files.json`.
   Artifacts serve only known file types; the script already drops `.bin`/`.frag` and renames
   `NOTICES` to `NOTICES.txt`. Limits: 256 files and 64 MiB per call, 512 files in the
   artifact. When an app's files change shape (e.g. its assets become a pack), list the old
   paths in `remove`: compare with `list_files` and send only what differs.
4. Open the app in a local server (`python3 -m http.server` in the output folder) and check it
   starts with no console errors before publishing. If a screen shows boxes instead of a
   symbol, add the font URL it requests to `FALLBACK_FONTS` in the script.

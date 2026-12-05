# Assets & dependencies: Needle Hour (`pinhole-bench`)

Owner: asset-art (assets), builders (dependencies). The legal-screen gate rejects the app if any
file under `app/assets/` is missing from this table.

> **Staging note.** `apps/pinhole-bench/app/` does not exist yet (scaffold not run). Every file in the
> table below is staged under `apps/pinhole-bench/art/` with the same relative path it must have under
> `app/` (for example `art/assets/icon/icon.svg` → `app/assets/icon/icon.svg`,
> `art/android/app/src/main/res/...` → `app/android/app/src/main/res/...`, `art/lib/theme/*.dart`
> → `app/lib/theme/`). After `python3 scripts/new_app.py pinhole-bench ...` the builder copies `art/*`
> into `app/` (overwriting the starter's launcher mipmaps), registers the asset folders in
> `pubspec.yaml`, and may then delete `art/`. new_app.py keeps this ASSETS.md (it only writes
> the template when the file is missing); the builder appends its own rows and dependencies.
> `../store/icon-512.png` is already in its final place.
>
> **Build note (flutter-builder, 2026-12-05):** `art/*` has been copied into `app/` (launcher mipmaps
> overwritten, `assets/images/`, `assets/formats.json` and `assets/drill_sizes.json` registered in pubspec;
> `assets/icon/*.svg` are kept as sources and not bundled; palette at
> `app/lib/theme/nh_palette.dart`). `art/` is left in place as the asset-art source of record.

## Visual identity
- Palette (hex): #E3EEF7 (pale sky, background / icon ground), #2E3440 (graphite, primary / plate / image plane), #F4C430 (sun yellow, accent / light cone); UI-only: #F6FAFD (card surface), #FFFFFF (text on graphite). Text on sun yellow is graphite (7.6:1).
- Typography: system default (Roboto on Android); no bundled font
- Icon silhouette: a graphite plate with a small round hole at the bottom; a sun-yellow inverted triangle (light cone) rises from the hole onto a graphite rectangle (image plane) that shows a small inverted yellow triangle, on pale sky. No camera body, no aperture blades, no needle, thread or sewing look.
- Empty-state motif (Cameras): the same hole-and-cone drawing in graphite only (cone at 35 % opacity, projected triangle in pale sky), transparent ground, `assets/images/empty_cameras.png` with 2.0x/3.0x variants (show at 120 dp).
- Icon pHash (store/icon-512.png, imagehash 4.3.2, same method as scripts/similarity_check.py --icons): `b034ce9bcf61309e`; Hamming distance on 2026-12-05: round-repeat 22, hook-across 30, meterless 32, mix-ledger 32, shaping-steps 36, float-rule 38, yarn-runway 38 (minimum 12): PASS


## Feature graphic brief (for growth-publisher)
1024x500, pale sky #E3EEF7 ground, centred composition: the hole-and-cone motif large in the centre (plate and hole near the lower third, the sun-yellow cone widening upward so it spans most of the width onto the graphite image plane), "Needle Hour" centred below in graphite #2E3440, Roboto bold. No icon tile, no camera body, no dark ground, no "game", "train", "practice" or "meter" wording. Draw in code (CustomPainter in a flutter-tester harness) from `assets/icon/icon-foreground.svg` geometry, flatten to RGB.

## Assets
| File (under app/) | Type | Source | Licence | URL / tool | Author | Credit needed? |
|---|---|---|---|---|---|---|
| assets/icon/icon.svg | icon source (SVG) | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| assets/icon/icon-foreground.svg | icon source (SVG) | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| assets/icon/icon-background.svg | icon source (SVG) | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-mdpi/ic_launcher.png | legacy launcher icon | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-mdpi/ic_launcher_foreground.png | adaptive icon foreground (also monochrome layer) | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-mdpi/ic_launcher_background.png | adaptive icon background | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-hdpi/ic_launcher.png | legacy launcher icon | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-hdpi/ic_launcher_foreground.png | adaptive icon foreground (also monochrome layer) | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-hdpi/ic_launcher_background.png | adaptive icon background | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-xhdpi/ic_launcher.png | legacy launcher icon | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-xhdpi/ic_launcher_foreground.png | adaptive icon foreground (also monochrome layer) | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-xhdpi/ic_launcher_background.png | adaptive icon background | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png | legacy launcher icon | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-xxhdpi/ic_launcher_foreground.png | adaptive icon foreground (also monochrome layer) | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-xxhdpi/ic_launcher_background.png | adaptive icon background | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png | legacy launcher icon | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_foreground.png | adaptive icon foreground (also monochrome layer) | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_background.png | adaptive icon background | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml | adaptive icon XML | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| assets/images/empty_cameras.svg | illustration source (SVG): monochrome hole-and-cone motif for the Cameras empty state | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| assets/images/empty_cameras.png | illustration 120x120 (1.0x), transparent | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| assets/images/2.0x/empty_cameras.png | illustration 240x240 (2.0x), transparent | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| assets/images/3.0x/empty_cameras.png | illustration 360x360 (3.0x), transparent | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| lib/theme/nh_palette.dart | theme tokens (Dart constants): palette | original | Original (studio) | hand-written Dart | asset-art | no |
| assets/drill_sizes.json | content data: 19 generic metric drill/needle-hole sizes, 0.10–1.00 mm in 0.05 steps | original | Original (studio) | compiled by flutter-builder from standard metric steps; no brand or catalogue data | flutter-builder | no |
| assets/formats.json | content data: 5 image formats (135 36×24, 6×6 56×56, 6×9 56×84, 4×5 96×120, custom) | original | Original (studio) | compiled by flutter-builder from the spec's standard image areas | flutter-builder | no |
| ../store/icon-512.png (apps/pinhole-bench/store/) | Play store icon 512x512 (RGB) | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| (Flutter SDK) fonts/MaterialIcons-Regular.otf, bundled via `uses-material-design: true` | icon font | Flutter SDK (Google Material Icons) | CC BY 4.0 | https://github.com/google/material-design-icons ; SDK `bin/cache/artifacts/material_fonts/MaterialIcons_LICENSE.txt` | Google | yes: credited in-app through studio_core `registerStudioLicenses()` and the Credits text |

## Dependencies (pub.dev)
| Package | Version | Licence | Why |
|---|---|---|---|
| studio_core | path | Original (studio) | shared core |
| material_ui | ^1.12.0 | BSD-3-Clause | UI widgets |
| flutter_local_notifications | ^22.0.0 (22.3.3) | BSD-3-Clause | Solargraphy reminders: one inexact local notification at 09:00 on the end date; boot receiver reschedules. Merges POST_NOTIFICATIONS and VIBRATE (approved 2026-12-05, matrix row 13). Pulls in flutter_local_notifications_platform_interface/linux/windows/web (BSD-3-Clause), dbus (MPL-2.0, Linux only, not in the Android build), xml, petitparser (MIT), http, http_parser, typed_data (BSD-3-Clause) |
| timezone | ^0.11.2 | BSD-2-Clause | TZDateTime required by the scheduling API (UTC only; no zone database lookup) |
| path_provider | ^2.1.6 | BSD-3-Clause | App-private documents folder for the one JSON data file (cameras, films, frames, solargraphy cards); no permission |
| shared_preferences | ^2.5.6 (dev only) | BSD-3-Clause | Tests reset the mock store used by studio_core's session tracker; the app itself stores nothing in it (already a transitive dependency of studio_core) |

# Assets & dependencies: Mix Ledger (`mix-ledger`)

Owner: asset-art (assets), builders (dependencies). The legal-screen gate rejects the app if any
file under `app/assets/` is missing from this table.

> **Staging note.** `apps/mix-ledger/app/` does not exist yet (scaffold not run). Every file in the
> table below is staged under `apps/mix-ledger/art/` with the same relative path it must have under
> `app/` (for example `art/assets/icon/icon.svg` → `app/assets/icon/icon.svg`,
> `art/android/app/src/main/res/...` → `app/android/app/src/main/res/...`, `art/lib/theme/*.dart`
> → `app/lib/theme/`). After `python3 scripts/new_app.py mix-ledger ...` the builder copies `art/*`
> into `app/` (overwriting the starter's launcher mipmaps), registers the asset folders in
> `pubspec.yaml`, and may then delete `art/`. new_app.py keeps this ASSETS.md (it only writes
> the template when the file is missing); the builder appends its own rows and dependencies.
> `../store/icon-512.png` is already in its final place.

## Visual identity
- Palette (hex): #E6ECEF (pale steel, background / icon ground), #1D4E5F (deep teal, primary / graduate / tallies), #F2A93B (amber, accent / Near limit / liquid in icon); UI-only: #8C4A3E (muted red-brown, Dump chip only), #D4EAE3 (Fresh chip), #D3E1E8 (In use chip), #3B2A08 (text on amber), #F7F9FA (card surface), #1B2328 (body text). **No safelight red** anywhere; the only red-family colour is the muted red-brown #8C4A3E.
- Status chips (background / text, WCAG contrast): Fresh #D4EAE3 / #1D4E5F 7.23:1 · In use #D3E1E8 / #1D4E5F 6.81:1 · Near limit #F2A93B / #3B2A08 6.91:1 · Dump #8C4A3E / #FFFFFF 6.64:1. Chips always carry their text label. Amber is never used as text on pale steel (1.67:1).
- Typography: system default (Roboto on Android); no bundled font
- Icon silhouette: a deep-teal conical measuring graduate (pour lip on the left, flat foot) with three graduation ticks on the left wall, a five-bar tally (four uprights and a strike) on its side and two more tallies under an amber liquid line, on pale steel. No bottle, no label, no lettering, no brand-like marks.
- Icon pHash (store/icon-512.png, imagehash 4.3.2, same method as scripts/similarity_check.py --icons): `e68e9b3189c66699`; Hamming distance on 2026-12-05: meterless 14, hook-across 24, shaping-steps 28, pinhole-bench 32, yarn-runway 34, round-repeat 36, float-rule 38 (minimum 12): PASS


## Feature graphic brief (for growth-publisher)
1024x500, pale steel #E6ECEF ground. Left half: a fanned stack of three batch cards rendered from the app's own batch-card widget (Fresh, In use, Near limit; user-style labels such as "Dev A, mixed 3 Nov", no kit or brand names), rotated about -6°, 0°, +6°. Right half: "Mix Ledger" in deep teal #1D4E5F, Roboto bold, right-aligned, with a one-line tagline under it in #1B2328. No icon tile, no dark ground, no safelight red. Render in a flutter-tester harness like hook-across (`app/test_store/`) and flatten to RGB.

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
| assets/formats.json | content (default format-equivalence table: 5 formats, no times, no brands) | original | Original (studio) | hand-written JSON from spec.md "Rules" | flutter-builder | no |
| lib/theme/ml_palette.dart | theme tokens (Dart constants): palette + Fresh / In use / Near limit / Dump chip colours | original | Original (studio) | hand-written Dart | asset-art | no |
| ../store/icon-512.png (apps/mix-ledger/store/) | Play store icon 512x512 (RGB) | original | Original (studio) | hand-written SVG (geometry written in Python by asset-art); rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| (Flutter SDK) fonts/MaterialIcons-Regular.otf, bundled via `uses-material-design: true` | icon font | Flutter SDK (Google Material Icons) | CC BY 4.0 | https://github.com/google/material-design-icons ; SDK `bin/cache/artifacts/material_fonts/MaterialIcons_LICENSE.txt` | Google | yes: credited in-app through studio_core `registerStudioLicenses()` and the Credits text |

## Dependencies (pub.dev)
| Package | Version | Licence | Why |
|---|---|---|---|
| studio_core | path | Original (studio) | shared core |
| material_ui | ^1.12.0 | BSD-3-Clause | UI widgets |
| path_provider | ^2.1.6 | BSD-3-Clause | App-private support folder for the ledger JSON file (batches, runs, clip tests); no permission |
| shared_preferences | ^2.5.6 | BSD-3-Clause | Settings only: format table, default clip multiplier, notification-asked flag (already a transitive dependency via studio_core) |

# Assets & dependencies: Round Repeat (`round-repeat`)

Owner: asset-art (assets), builders (dependencies). The legal-screen gate rejects the app if any
file under `app/assets/` is missing from this table.

## Visual identity
- Palette (hex): #DCE6D9 (sage mist, background / icon ground), #1F4A3A (bottle green, primary / ring / bands), #E36F7A (coral, breaks and accents / middle band / start-of-round marker)
- Typography: system default (Roboto on Android, platform font); no bundled font
- Icon silhouette: a thick bottle-green ring (the round) holding three stacked flat horizontal bands: sage dots on green, green squares on coral, sage x-crosses on green; a coral start-of-round marker crosses the ring at 12 o'clock; on sage. No V-stitch glyphs, no diamond, no float-rule motif
- Icon pHash (store/icon-512.png, imagehash 4.3.2 via scripts/similarity_check.py --icons): `b9c996964f33388c`; Hamming distance to our other icons on 2026-12-03: float-rule 22, shaping-steps 30, yarn-runway 32, hook-across 38 (minimum 12): PASS

## Assets
| File (under app/) | Type | Source | Licence | URL / tool | Author | Credit needed? |
|---|---|---|---|---|---|---|
| assets/content/items.json | content | original | Original (studio) | – | asset-art | no |
| assets/icon/icon.svg | icon source (SVG) | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| assets/icon/icon-foreground.svg | icon source (SVG) | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| assets/icon/icon-background.svg | icon source (SVG) | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-mdpi/ic_launcher.png | legacy launcher icon | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-mdpi/ic_launcher_foreground.png | adaptive icon foreground (also monochrome layer) | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-mdpi/ic_launcher_background.png | adaptive icon background | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-hdpi/ic_launcher.png | legacy launcher icon | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-hdpi/ic_launcher_foreground.png | adaptive icon foreground (also monochrome layer) | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-hdpi/ic_launcher_background.png | adaptive icon background | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-xhdpi/ic_launcher.png | legacy launcher icon | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-xhdpi/ic_launcher_foreground.png | adaptive icon foreground (also monochrome layer) | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-xhdpi/ic_launcher_background.png | adaptive icon background | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png | legacy launcher icon | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-xxhdpi/ic_launcher_foreground.png | adaptive icon foreground (also monochrome layer) | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-xxhdpi/ic_launcher_background.png | adaptive icon background | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png | legacy launcher icon | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_foreground.png | adaptive icon foreground (also monochrome layer) | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_background.png | adaptive icon background | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml | adaptive icon XML | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |
| ../store/icon-512.png (apps/round-repeat/store/) | Play store icon 512x512 | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |

## Dependencies (pub.dev)
| Package | Version | Licence | Why |
|---|---|---|---|
| studio_core | path | Original (studio) | shared core |
| material_ui | ^1.12.0 | BSD-3-Clause | UI widgets |

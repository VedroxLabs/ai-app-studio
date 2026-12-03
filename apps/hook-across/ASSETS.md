# Assets & dependencies: Hook Across (`hook-across`)

Owner: asset-art (assets), builders (dependencies). The legal-screen gate rejects the app if any
file under `app/assets/` is missing from this table.

## Visual identity
- Palette (hex): #EEE8F4 (pale lilac, background / icon ground), #4A2545 (deep plum, primary / hook / sc tag), #6FC2A0 (mint, changed terms / thumb rest / dc tag); UI-only: #E0A33A (amber, ambiguous terms, not in icon)
- Typography: system default (Roboto on Android, platform font); no bundled font
- Icon silhouette: a deep plum crochet hook bent into a bridge arc (mint thumb rest at the apex, curled hook head on the right) spanning two small tags, a plum "sc" tag and a mint "dc" tag, on pale lilac; lettering drawn as SVG paths (no font); no flags, no frogs
- Icon pHash (store/icon-512.png, imagehash 4.3.2 via scripts/similarity_check.py --icons): `b0e6c73838c76732`; Hamming distance to our other icons on 2026-12-03: yarn-runway 20, shaping-steps 34, round-repeat 38, float-rule 42 (minimum 12): PASS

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
| ../store/icon-512.png (apps/hook-across/store/) | Play store icon 512x512 | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow 13.0.0 | asset-art | no |

## Dependencies (pub.dev)
| Package | Version | Licence | Why |
|---|---|---|---|
| studio_core | path | Original (studio) | shared core |
| material_ui | ^1.12.0 | BSD-3-Clause | UI widgets |

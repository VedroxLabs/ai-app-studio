# Assets & dependencies: Yarn Runway (`yarn-runway`)

Owner: asset-art (assets), builders (dependencies). The legal-screen gate rejects the app if any
file under `app/assets/` is missing from this table.

## Visual identity
- Palette (hex): #A9D3EE (soft sky blue, background), #2E3338 (charcoal, primary), #F2C230 (sunflower yellow, accent / verdict highlight); UI-only: #C8423B (red, "Short" verdict only, not in icon)
- Typography: system default (Roboto on Android, platform font); no bundled font
- Icon silhouette: single charcoal yarn strand with a loose tail and one open loop that straightens into a horizontal runway line (sky-blue ply ticks, yellow edge lights) ending at a pole with a small yellow/charcoal checkered finish flag, on sky blue

## Assets
| File (under app/) | Type | Source | Licence | URL / tool | Author | Credit needed? |
|---|---|---|---|---|---|---|
| assets/icon/icon.svg | icon source (SVG) | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow | asset-art | no |
| assets/icon/icon-foreground.svg | icon source (SVG) | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow | asset-art | no |
| assets/icon/icon-background.svg | icon source (SVG) | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow | asset-art | no |
| android/app/src/main/res/mipmap-mdpi/ic_launcher.png | legacy launcher icon | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow | asset-art | no |
| android/app/src/main/res/mipmap-mdpi/ic_launcher_foreground.png | adaptive icon foreground | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow | asset-art | no |
| android/app/src/main/res/mipmap-mdpi/ic_launcher_background.png | adaptive icon background | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow | asset-art | no |
| android/app/src/main/res/mipmap-hdpi/ic_launcher.png | legacy launcher icon | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow | asset-art | no |
| android/app/src/main/res/mipmap-hdpi/ic_launcher_foreground.png | adaptive icon foreground | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow | asset-art | no |
| android/app/src/main/res/mipmap-hdpi/ic_launcher_background.png | adaptive icon background | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow | asset-art | no |
| android/app/src/main/res/mipmap-xhdpi/ic_launcher.png | legacy launcher icon | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow | asset-art | no |
| android/app/src/main/res/mipmap-xhdpi/ic_launcher_foreground.png | adaptive icon foreground | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow | asset-art | no |
| android/app/src/main/res/mipmap-xhdpi/ic_launcher_background.png | adaptive icon background | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow | asset-art | no |
| android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png | legacy launcher icon | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow | asset-art | no |
| android/app/src/main/res/mipmap-xxhdpi/ic_launcher_foreground.png | adaptive icon foreground | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow | asset-art | no |
| android/app/src/main/res/mipmap-xxhdpi/ic_launcher_background.png | adaptive icon background | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow | asset-art | no |
| android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png | legacy launcher icon | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow | asset-art | no |
| android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_foreground.png | adaptive icon foreground | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow | asset-art | no |
| android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_background.png | adaptive icon background | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow | asset-art | no |
| android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml | adaptive icon XML | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow | asset-art | no |
| ../store/icon-512.png (apps/yarn-runway/store/) | Play store icon 512x512 | original | Original (studio) | hand-written SVG; rendered with cairosvg 2.9.1 + Pillow | asset-art | no |
| (Flutter SDK) fonts/MaterialIcons-Regular.otf, bundled into the APK via `uses-material-design: true` | icon font | Flutter SDK (Google Material Icons) | CC BY 4.0 | https://github.com/google/material-design-icons ; SDK `bin/cache/artifacts/material_fonts/MaterialIcons_LICENSE.txt` | Google | yes: credited in-app through studio_core `registerStudioLicenses()` (LicenseRegistry) and the Credits text |
| ../store/feature-graphic.png (apps/yarn-runway/store/) | Play feature graphic 1024x500 | original: rendered from the app's own widgets (app/test_store/) | Original (studio); text set in Roboto (Apache-2.0, Flutter SDK `material_fonts/Roboto_LICENSE.txt`, used for store graphics only, not bundled in the app); icons from Material Icons (CC BY 4.0, credited in-app) | flutter test golden render | asset-art / builder | no (Roboto is Apache-2.0; Material Icons credited in-app) |
| ../store/screenshots/01-projects.png (apps/yarn-runway/store/) | Play store screenshot | original: rendered from the app's own widgets (app/test_store/) | Original (studio); text set in Roboto (Apache-2.0, Flutter SDK `material_fonts/Roboto_LICENSE.txt`, used for store graphics only, not bundled in the app); icons from Material Icons (CC BY 4.0, credited in-app) | flutter test golden render | asset-art / builder | no (Roboto is Apache-2.0; Material Icons credited in-app) |
| ../store/screenshots/02-runway-check.png (apps/yarn-runway/store/) | Play store screenshot | original: rendered from the app's own widgets (app/test_store/) | Original (studio); text set in Roboto (Apache-2.0, Flutter SDK `material_fonts/Roboto_LICENSE.txt`, used for store graphics only, not bundled in the app); icons from Material Icons (CC BY 4.0, credited in-app) | flutter test golden render | asset-art / builder | no (Roboto is Apache-2.0; Material Icons credited in-app) |
| ../store/screenshots/03-verdict-makes-it.png (apps/yarn-runway/store/) | Play store screenshot | original: rendered from the app's own widgets (app/test_store/) | Original (studio); text set in Roboto (Apache-2.0, Flutter SDK `material_fonts/Roboto_LICENSE.txt`, used for store graphics only, not bundled in the app); icons from Material Icons (CC BY 4.0, credited in-app) | flutter test golden render | asset-art / builder | no (Roboto is Apache-2.0; Material Icons credited in-app) |
| ../store/screenshots/04-verdict-short.png (apps/yarn-runway/store/) | Play store screenshot | original: rendered from the app's own widgets (app/test_store/) | Original (studio); text set in Roboto (Apache-2.0, Flutter SDK `material_fonts/Roboto_LICENSE.txt`, used for store graphics only, not bundled in the app); icons from Material Icons (CC BY 4.0, credited in-app) | flutter test golden render | asset-art / builder | no (Roboto is Apache-2.0; Material Icons credited in-app) |
| ../store/screenshots/05-stripes.png (apps/yarn-runway/store/) | Play store screenshot | original: rendered from the app's own widgets (app/test_store/) | Original (studio); text set in Roboto (Apache-2.0, Flutter SDK `material_fonts/Roboto_LICENSE.txt`, used for store graphics only, not bundled in the app); icons from Material Icons (CC BY 4.0, credited in-app) | flutter test golden render | asset-art / builder | no (Roboto is Apache-2.0; Material Icons credited in-app) |
| ../store/screenshots/06-buy-estimate.png (apps/yarn-runway/store/) | Play store screenshot | original: rendered from the app's own widgets (app/test_store/) | Original (studio); text set in Roboto (Apache-2.0, Flutter SDK `material_fonts/Roboto_LICENSE.txt`, used for store graphics only, not bundled in the app); icons from Material Icons (CC BY 4.0, credited in-app) | flutter test golden render | asset-art / builder | no (Roboto is Apache-2.0; Material Icons credited in-app) |

## Dependencies (pub.dev)
| Package | Version | Licence | Why |
|---|---|---|---|
| studio_core | path | Original (studio) | shared core |
| material_ui | ^1.12.0 | BSD-3-Clause | UI widgets |
| shared_preferences | ^2.5.6 | BSD-3-Clause | Local-only storage of saved runway checks, readings and unit settings (already a transitive dependency via studio_core) |

# Starters

| Starter | Use for | Package name |
|---|---|---|
| `flutter_app/` | Simple and mid-tier apps (content, tools, quizzes) | `studio_app` |
| `flame_game/` | Casual and hyper-casual games (Flutter + Flame) | `studio_game` |

Both depend on `packages/studio_core` for consent, ads, analytics and settings.

Banners: the starters use a bottom-bar `BannerSlot`. For a banner inside scrolling content
(after results, at the end of a list), use `ContentBanner` from `studio_core`. Never hand-roll
the gap, divider or inset handling. Put `ContentBanner.actionBarTopPadding` above the button of
any pinned action bar.

**Never copy these by hand.** Run:

```bash
python3 scripts/new_app.py <slug> --name "<App Name>" --kind app|game
```

This copies the starter into `apps/<slug>/app`, renames the package, fixes the `studio_core`
path, generates the Android project (`flutter create --platforms=android`), and injects the
AdMob **test** App ID into `AndroidManifest.xml`. Without that App ID the ads SDK crashes at
launch.

The starters keep no `android/` folder. CI generates it the same way, so the starter stays
small and always matches the current Flutter template.

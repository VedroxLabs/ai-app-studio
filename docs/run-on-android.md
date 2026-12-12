# Run an app on your Android phone or emulator

This repo is a **monorepo**: it holds many apps, one per folder. The repo root is not an app,
so Android Studio has nothing to run if you open the root. Open **one app's folder** instead.

Every app lives in `apps/<app-name>/app/`. Examples: `apps/shaping-steps/app`,
`apps/yarn-runway/app`, `apps/hook-across/app`, `apps/round-repeat/app`, `apps/float-rule/app`.

## One-time setup

1. **Flutter 3.50.1 (stable) or newer.** The apps need Dart 3.13, which ships with Flutter 3.50.
   In a terminal run `flutter --version`. If it is older, run `flutter upgrade`.
   If you don't have Flutter, install it from https://docs.flutter.dev/get-started/install/macos.
2. **Android Studio plugins.** Settings → Plugins → Marketplace → install **Flutter**
   (it also installs **Dart**). Restart Android Studio.
3. **Tell Android Studio where Flutter is.** Settings → Languages & Frameworks → Flutter →
   Flutter SDK path (for example `~/development/flutter`). Run `which flutter` in a terminal and
   drop the trailing `/bin/flutter` to get the path.
4. **Android toolchain.** Run `flutter doctor`. Fix anything marked ✗ under "Android toolchain"
   (usually `flutter doctor --android-licenses`, then answer `y`).

## Run one app

1. In Android Studio: **File → Open…** and pick the app folder, for example
   `ai-app-studio/apps/shaping-steps/app`. Do **not** pick the repo root, and do **not** pick the
   app's `android/` subfolder.
2. When the yellow banner says "Pub get has not been run", click **Get dependencies**. Or, in the
   Terminal tab: `flutter pub get`. This also creates `android/local.properties`, which Android
   Studio needs before it can sync Gradle.
3. Pick a device in the toolbar device menu:
   - **Emulator:** Device Manager → Create device (any Pixel, API 34) → start it.
   - **Phone:** turn on Developer options and USB debugging, plug it in, tap "Allow".
4. Make sure the run configuration says **main.dart**, then press the green ▶ Run button.
   The first build downloads Gradle and Android libraries and can take 5–10 minutes.

Terminal equivalent, from the repo root:

```sh
cd apps/shaping-steps/app
flutter pub get
flutter devices          # check your phone or emulator is listed
flutter run
```

## If it still fails

| Message | Fix |
|---|---|
| "The current Dart SDK version is … requires SDK version ^3.13.0" | Your Flutter is too old: `flutter upgrade` |
| "flutter.sdk not set in local.properties" | Run `flutter pub get` inside the app folder |
| No "main.dart" run option / Run button greyed out | You opened the repo root or `android/`. Open `apps/<name>/app` |
| "Dart SDK is not configured" | Set the Flutter SDK path (setup step 3) |
| Gradle needs Java 17+ | Settings → Build Tools → Gradle → Gradle JDK → pick the bundled JetBrains Runtime (jbr-21) |

Ads show Google's **test** ads. That is expected: no real AdMob account exists yet.

## Just want to try an app on a phone?

CI builds a debug APK of every changed app (`app-ci` workflow, artifact `<app>-debug-apk`, kept
7 days). Download it from the run's page on GitHub, copy it to the phone and open it. Android will
ask you to allow installs from that source.

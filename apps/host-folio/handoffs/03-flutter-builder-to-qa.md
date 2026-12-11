# Handoff 03: flutter-builder → qa

- **App:** `host-folio` (Host Folio) · **Stage:** build → qa · **Date:** 2026-12-07

## Delivered
- `apps/host-folio/app/`: scaffolded with `python3 scripts/new_app.py host-folio --name "Host Folio" --kind app --no-ads` (`packages/studio_base` only, no `studio_core` fork). It implements spec screens 1–10.
  - Screens: Welcome; Dinners; Dinner with the inline guard; Add dish; Table; Cards; Guests; Dish book; Monogram & edition; Settings.
  - Code is in `lib/features/`, config in `lib/app/app_config.dart`, and all strings in `lib/app/strings.dart`.
- Art from `apps/host-folio/art/` is copied into `app/assets/**`, `app/android/app/src/main/res/**` and `app/lib/theme/hf_palette.dart`. Assets and both OFL font families are registered in `pubspec.yaml`, and both OFL texts are registered with `LicenseRegistry` (`lib/main.dart`).
- `app/tool/edition_tool.dart`: a pure-Dart signing tool with no key inside.
  - `keygen` refuses any directory inside a git repository.
  - `issue` refuses Founding numbers 0 and 301, any reuse, a 3rd Guest code and a 6th Review code.
  - The log next to the key records numbers and dates only.
- `app/tool/edition_test_keys.txt`: the list of test-key fingerprints (public fingerprints only).
- `app/android/app/build.gradle.kts`: the release-bundle key gate.
  - `bundleRelease` fails with "Host Folio release bundle refused: …" when `EDITION_PUBLIC_KEY` is missing, malformed, a test key (`hfpk1test.` prefix) or a listed fingerprint.
  - Checked against a Gradle stub (2026-12-07): missing, test, malformed and listed keys were refused; a real key built.
- `app/android/app/src/main/res/xml/{data_extraction_rules,backup_rules}.xml`: these exclude all app data from cloud backup and allow device-to-device transfer (HF-5).
- `app/android/app/src/main/kotlin/.../MainActivity.kt`: a Storage Access Framework save/open channel (no plugin, no permission).
- `apps/host-folio/ASSETS.md`: the Dependencies table and builder notes.

## Definition of done (met?)
- [x] `flutter pub get`, `dart format --set-exit-if-changed lib test`, `flutter analyze` (no issues) and `flutter test` (**45 tests passed**) all pass locally.
- [x] app-ci run https://github.com/VedroxLabs/ai-app-studio/actions/runs/47732054613 on `3bf96e4`:
  - passed: build (format, analyze, test, debug APK); emulator-smoke on API 24 and API 34; release-manifest.
  - failed: release-guard only. This is expected: the privacy URL is a placeholder and the release build is debug-signed (RP items).
- [x] `pubspec.lock` has no `google_mobile_ads`, `user_messaging_platform`, `in_app_purchase`, Firebase, `studio_core` or `google_fonts`. This is enforced by `test/policy_test.dart` and `test/no_ads_dependency_test.dart`.
- [~] **Release APK permissions** (apkanalyzer, CI): `com.vedroxlabs.host_folio.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` only.
  - It is the app's own signature-level permission, added by androidx.core.
  - There is no INTERNET, ACCESS_NETWORK_STATE or AD_ID, and no `com.google.android.gms.ads` component.
  - It is not stripped, because handoff 02 requires compliance sign-off for any `tools:node="remove"` beyond the three set by `new_app.py`. **compliance-gate must approve it or ask for removal.**
- [x] The tests cover:
  - guard served-before, planned and avoids matching;
  - re-runs on guest, dish and date edits; Keep anyway; never blocking;
  - forbidden words; seating hints and Mix it up (zero repeats);
  - all 3 card types to PDF on A4, Letter and A5 and to PNG;
  - edition codes with ephemeral keys: valid seals; tampered, wrong-key, garbage and out-of-range codes; bundles; tool caps;
  - release-key policy; encrypted backup round trip, wrong passphrase and tampering;
  - delete guest and delete all (row counts); sample create and remove;
  - 200% font at 360×640 in both themes; ≤ 3 taps to the first dinner.

## Spec deviations / decisions
1. **Release-key gate covers app bundles only.** It applies to `bundleRelease`, the Play artifact, not to `assembleRelease`. CI's release-manifest job builds a release APK without a key. A release-mode app never activates a test key, and with no key it shows codes as inactive.
2. **Guard date rule.** "Had this" means another dinner before today; "also planned for" means today or later.
   - Inline notes name the guest: "Your note says: Priya avoids mushrooms".
   - Avoids phrases that start with a verb read "Your note says: Daniel, not fond of coriander".
3. **Founding-only layouts are hidden without a code.** They are not shown locked. Review codes also unlock them, so the reviewer can see them.
4. **Backup KDF.** It uses PBKDF2-HMAC-SHA256 with 600,000 iterations, not Argon2id. It runs in an isolate with progress.
5. **Seal display.** With a code, a small seal appears on every layout, with a "Show my seal" toggle. Founding layouts always carry the seal.
6. **Exports and sample seating.** Thank-you cards are one per guest ("Name, message"). PNG exports the face shown in the preview; PDF exports all cards. Sample dinners are seated in guest order.
7. **Palette import fix.** `hf_palette.dart` from asset-art did not compile because `Cubic` was not imported. The import is fixed in the app copy, and asset-art should fix the generator.
8. **Not measured on a device:** cold start under 2 s, 60 fps drag and menu PDF under 3 s. On the test host the PDF takes under 3 s.

## Open issues / risks
- The app-private permission above needs a compliance ruling.
- F-19 (the real key) and F-20 (distribution) are open. There is no Review code for the Play reviewer until F-19 is done. F-16 (paid listing) is open.
- Debug and profile manifests keep Flutter's own INTERNET permission (by design of `new_app.py`).

## Asks of the receiver
1. **qa:** run `checklists/qa-release.md` on the CI debug APK. Check TalkBack labels (seats, crest picker, seal), both themes, and 200% font on a real device. Check the timing items in deviation 8.
2. **qa:** for edition checks, generate a throwaway key outside the repo, then build debug with `--dart-define=EDITION_PUBLIC_KEY=<hfpk1test.… value>`:
   ```
   cd apps/host-folio/app && dart run tool/edition_tool.dart keygen --out "$(mktemp -d)" --test
   ```
3. **Founder (F-19), one-line keygen:** run this on an offline machine. Keep the `.hfkey` file and `issuance-log.csv` outside the repo.
   ```
   cd apps/host-folio/app && dart run tool/edition_tool.dart keygen --out <dir outside the repo>
   ```
4. Return to **product-spec** for acceptance, then compliance-gate (permission ruling), uniqueness and legal.

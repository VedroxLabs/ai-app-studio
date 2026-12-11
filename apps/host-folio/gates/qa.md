---
gate: qa
app: host-folio
verdict: PASS
reviewer: qa
date: 2026-12-11
attempt: 2
---

# QA gate: Host Folio (attempt 2, delta re-test)

## Verdict
**PASS.** All four attempt-1 defects are fixed in `8ea8068`, the full automated suite is green with nothing skipped, and CI on `8ea8068` passes build, release-manifest and emulator smoke on API 24 and API 34. The device checks listed under attempt-1 deviation 6 are still owed. They do not block this gate, but the Orchestrator must track them as a pre-`live` item.

Tested: clean worktree at `origin/claude/project-thread-o8otn6` HEAD `b2794ef`. Host Folio app code there is identical to `8ea8068`; the later commits touch other apps only. The main checkout's uncommitted `packages/` and `apps/host-folio/store` edits were not used.

## Automated (checklist)
- [x] `dart format --set-exit-if-changed lib test tool`: 45 files, 0 changed.
- [x] `flutter analyze`: no issues.
- [x] `flutter test`: 53/53 pass, 0 skipped (no `skip:` in `test/`). This includes `qa_reach_test.dart` (4) and `qa_backup_malformed_test.dart` (4).
- [x] `flutter build apk --debug`: CI run https://github.com/VedroxLabs/ai-app-studio/actions/runs/47765655275 (workflow_dispatch, slug host-folio, head `8ea8068`), job `build` passed. There is no Android SDK on the QA host.
- [x] `app-ci` emulator smoke, same run: API 24 passed and API 34 passed.
- [x] release-manifest passed. release-guard failed on exactly the two expected RP items: `PRIVACY_POLICY_URL is not set` and `release is signed with the debug key`. Both are by design until the Founder provides them.

## Defect verification
| # | Attempt-1 defect | Status | Evidence |
|---|---|---|---|
| D1 | Malformed backup gives an uncaught `StateError` | FIXED | `_decrypt` now validates the header (must be a Map; salt and nonce must be Strings; base64 must decode to 16 B and 12 B; iterations must be 1..10,000,000) inside `try`, and anything else becomes `BackupException('notABackup')`. `_worker` and `_restore` also catch `Object`. `test/qa_backup_malformed_test.dart` is byte-identical to appendix B and passes 4/4. The round-trip, wrong-passphrase and tamper tests still pass, and the encoder writes a 16 B salt and a 12 B AES-GCM nonce, so real backups are not rejected. |
| D2 | SAF I/O on the main thread, unbounded read | FIXED (code review) | `MainActivity.kt`: I/O runs on a single-thread executor and results are posted to the main looper. `OpenableColumns.SIZE` is checked before the read, and `readCapped` stops past 50 MB, both returning `tooLarge`. `Throwable` (including OOM) becomes `result.error("io")`. A null output stream is an error. `startActivityForResult` failure is caught. The executor is shut down in `onDestroy`. The CI emulator smoke passes; the SAF picker itself is a device check (below). |
| D3 | Unhandled `PlatformException` | FIXED | `_backup`, `_restore` (`openDocument` and `decryptBackup`) and `CardsScreen._export` are wrapped. `tooLarge` shows `notABackup`, other errors show the new `couldNotOpen` string, and save/share errors show `notSaved`. QA wrote the regression test `qa_channel_errors_test.dart` (appendix C). It passes 2/2 (`io` and `tooLarge` on Restore, no exception, correct message). It is not committed to the app; the builder may adopt it. |
| D4 | No reachability tests for Add dish and Dish book | FIXED | `test/qa_reach_test.dart` is byte-identical to appendix A and passes 4/4 (1.0x and 2.0x font). |

## New risks from the diff (non-blocking)
- **N1 (flutter-builder, minor):** `AppConfig.testKeyFingerprints` (new runtime check that rejects listed test-key fingerprints in release) and `tool/edition_test_keys.txt` both say "a test keeps the two in sync (test/edition_test.dart)". No such test exists, and the new `testFingerprints` parameter has no test. Both lists are empty today, so nothing is wrong now. Add the sync test and one release-mode rejection case next time this app is touched.
- Restore of an oversized file (`tooLarge`) says "This file is not a Host Folio backup." That is acceptable wording.
- The other 300+ files in `b22ffd7..8ea8068` are `apps/cable-harp` (a separate app) and `apps/host-folio/app/test_store/` (the store screenshot harness, outside `test/`, so it is not part of the gate suite).

## Acceptance criteria (spec.md): changes since attempt 1
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 2 | Zero permissions | OPEN: compliance ruling | Unchanged: only the androidx `com.vedroxlabs.host_folio.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (app-private, signature-level). compliance-gate must rule on it. |
| 9 | Backup [HF-5] | PASS | D1 fixed (see above). Cloud exclusion, round trip, wrong passphrase, tamper and lost-passphrase warning are unchanged and pass. |
| 12 | Craft | PARTIAL: device owed | Unchanged: cold start, 60 fps and TalkBack are owed on a device. |
| 14 | Checklist, analyze, test | PASS | D1-D4 closed. |

Every other criterion (1, 3, 4, 5, 6, 7, 8, 10, 11, 13) keeps its attempt-1 result of PASS (4 and 5: logic PASS, timing on a device). The touched code does not affect them, and their tests still pass.

## Deviation rulings
Attempt-1 rulings 1-6 stand unchanged (below). The ruling 1 gap "runtime rejects test keys by prefix only" is now partly closed by `testKeyFingerprints`; see N1.

## Device checks still owed (pre-`live`, Orchestrator to track)
They need a physical mid-range or low-end device, or Firebase Test Lab once the Founder creates Firebase:
1. AC12: cold start under 2 s; 60 fps seating drag, no jank in a profile run.
2. AC5: menu PDF under 3 s (PDF generation runs on the UI isolate).
3. Backup key-derivation time at 600k iterations on a low-end device.
4. TalkBack pass; both themes and 200% font visually.
5. Back behaviour on a device.
6. SAF save and open with a real provider (local, Drive), including a large non-backup file, which should give the "not a backup" message without a crash or ANR.

## For other gates
- **compliance-gate:** rule on `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (AC2).
- **asset-art:** the `hf_palette.dart` generator `Cubic` import fix is still owed.

## Appendix C: `test/qa_channel_errors_test.dart` (passes 2/2 on 8ea8068)
```dart
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:host_folio/app/strings.dart';
import 'package:host_folio/app/studio_app.dart';
import 'package:host_folio/features/platform/file_export.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_base/testing.dart';

import 'support.dart';

class _ThrowingFiles extends FileExport {
  const _ThrowingFiles(this.code);
  final String code;

  @override
  Future<Uint8List?> openDocument() async =>
      throw PlatformException(code: code, message: 'qa');

  @override
  Future<bool> saveDocument(
    String name,
    String mimeType,
    Uint8List bytes,
  ) async => throw PlatformException(code: code, message: 'qa');
}

void main() {
  setUp(rootBundle.clear);

  final cases = {'io': Strings.couldNotOpen, 'tooLarge': Strings.notABackup};
  for (final e in cases.entries) {
    testWidgets('QA: restore with channel error ${e.key} shows a message', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 640) * 3;
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final c = await tester.runAsync(sampleController);
      await tester.pumpWidget(
        StudioApp(
          services: fakeStudioBaseServices(),
          controller: c!,
          files: _ThrowingFiles(e.key),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(Strings.settingsTitle));
      await tester.pumpAndSettle();
      final tile = find.text(Strings.restoreBackup);
      await tester.scrollUntilVisible(
        tile,
        200,
        scrollable: find.byType(Scrollable).last,
      );
      await tester.tap(tile);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.text(e.value), findsOneWidget);
    });
  }
}
```

---

# Attempt 1 (2026-12-07, FAIL): kept for history


### Verdict
**FAIL**: the automated suite is green and CI passes, but there are four defects. A malformed or foreign backup file fails restore with an uncaught `StateError` and no message (D1). The SAF open/save does file I/O on the Android main thread and reads any picked file whole, with no size cap, which risks an OOM crash or ANR (D2). Platform-channel failures in export, backup and restore are not caught (D3). Two spec screens (Add dish, Dish book) had no reachability test (D4).

Tested: app code at `3bf96e4` (HEAD `b0d8ae6` adds only the handoff). I tested in a clean worktree because other agents have uncommitted `packages/studio_base` edits in the main checkout.

### Checklist results (`checklists/qa-release.md`)

### Automated
- [x] `dart format --set-exit-if-changed lib test tool`: 43 files, 0 changed.
- [x] `flutter analyze`: no issues.
- [x] `flutter test`: 45/45 pass, none skipped.
- [x] `flutter build apk --debug`: green in CI run https://github.com/VedroxLabs/ai-app-studio/actions/runs/47732054613 (job `build`, head `3bf96e4`). There is no Android SDK on the QA host, so I could not rebuild it locally.
- [x] `app-ci` emulator smoke: API 24 passed (pid 3987 after 20 s) and API 34 passed (pid 3227 after 20 s), same run.

### Required tests exist
- [x] App boots to home (`app_test` first run: Welcome → Start fresh → Dinners).
- [!] Every screen in `spec.md` is reachable. Before QA, screens 1, 2, 3, 5, 6, 7, 9 and 10 were covered. Screens 4 (Add dish) and 8 (Dish book) were not. QA wrote `test/qa_reach_test.dart` (appendix A). Its 4 tests pass at 1.0x and 2.0x font, so this is a test-gap defect, not an app bug → **D4**.
- n/a Consent before ads: ads-free `studio_base` app; there is no `ConsentService` or `AdsService`. `no_ads_dependency_test` and `policy_test` prove the absence.
- n/a No ad on first screen: no ads SDK.
- n/a Interstitial cap: no ads.
- n/a Games: not a game.

### Manual / judgement
- [x] Every acceptance criterion checked (table below).
- [x] Back behaviour, by code review: every pushed route uses `MaterialPageRoute`. Sheets and dialogs pop normally. The only `PopScope(canPop:false)` is the progress dialog, which is always popped in `finally`. Deleting a dinner pops before it deletes. Delete all returns to the first route, which then shows Welcome (tested). A device pass is still owed.
- [x] Text at 1.3x and 2.0x: the existing tests use 200% on 360×640 in both themes. QA's tests add Add dish, Dish book, a dish page, Monogram and Settings at 2.0x. No overflow exceptions.
- [x] Dark mode: Candlelight theme exercised in the 200% test. Visual check on a device still owed.
- [x] Offline launch: the app has no network code (`policy_test`) and no INTERNET permission in release. Startup reads only local SQLite.
- [x] Settings has privacy policy (`StudioBaseSettingsTiles`, placeholder URL, RP item), licences (plus OFL fonts registered) and no privacy-options tile (correct for an app with no ads).
- [x] No placeholder/debug UI. "Codes are not active in this build." shows only when no key is compiled in, and a release bundle cannot be built without a key. Minor: the ternary in `dinner_screen.dart` `known == null ? Strings.addToMenu : Strings.addToMenu` has identical branches (cosmetic, no defect).

### Performance
- [ ] Cold start < 2 s (spec AC12) / < 3 s (checklist): **device check owed** (builder deviation 8).
- [ ] 60 fps seating drag and no jank in a profile run: **device check owed**.
- Host measurements: `mixItUp` worst case is 6 ms on a 14-seat round table and 4 ms on a 20-seat long table, each with three prior dinners of repeats. The node budget is 400k, so there is no ANR risk from seating. Menu PDF is < 3 s on the host (builder). PDF generation runs on the UI isolate, so measure it on a low-end device.

### Acceptance criteria (spec.md)
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Scaffold [HF-1] | PASS | `no_ads_dependency_test`, `policy_test` (pubspec.lock); depends on `studio_base` only |
| 2 | Zero permissions [HF-2, HF-12] | OPEN: compliance ruling | CI `release-manifest` (apkanalyzer): only `com.vedroxlabs.host_folio.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (androidx.core, app-private, signature-level). No INTERNET, ACCESS_NETWORK_STATE, AD_ID or `gms.ads`. The letter of AC2 says "no uses-permission", so compliance-gate must accept it or order `tools:node="remove"` |
| 3 | Guard [U1, HF-4] | PASS | `guard_test`, `app_test` (inline note, Keep anyway). QA test: the Add dish preview shows "Priya had this on 12 Oct 2026" and "Mei avoids olives" before confirming, and saving is not blocked. Forbidden-word scan in `policy_test`; my grep of `lib` was clean |
| 4 | Seating | PASS (logic); drag feel owed on device | `seating_test`: neighbours on both shapes, sat-together hint, across on long tables, Mix it up adds zero avoidable repeats, drag/drop swap/unseat |
| 5 | Cards [U6] | PASS except timing (device) | `cards_test`: 8 layouts (2 Founding-only), ≥ 8 crests, 3 types × A4/Letter/A5 PDF and PNG, bundled fonts |
| 6 | Edition | PASS | `edition_test`: ephemeral keys; valid/tampered/wrong-key/garbage/out-of-range; bundle; tool caps 0/301/reuse/3rd Guest/6th Review; no key file in the repo; release-key policy. The Gradle gate code reviewed in `android/app/build.gradle.kts`. See deviation 1 |
| 7 | Usable without code [HF-8] | PASS | `app_test` monogram (no-code line); `policy_test` wording scan; Founding layouts hidden without a code |
| 8 | Fields [HF-3] | PASS | `policy_test` guest-fields test; `models.dart` Guest = name, likes, avoids, notes, sample |
| 9 | Backup [HF-5] | **FAIL** (D1) | Cloud exclusion present in `data_extraction_rules.xml` and `backup_rules.xml`. Round trip, wrong passphrase, tamper and lost-passphrase warning pass. A **malformed file does not fail cleanly**: `test/qa_backup_malformed_test.dart` fails 3 of 4 cases with `StateError` |
| 10 | Deletion | PASS | `store_test`: delete guest (rows, guard, cards) and delete all (row counts) |
| 11 | Scope [U3] | PASS | `policy_test` scope scan; grep clean |
| 12 | Craft | PARTIAL: device owed | 200% font both themes (tests); ≤ 3 taps to first dinner (test). Cold start, 60 fps and TalkBack on a device are owed. TalkBack labels exist in code for seats (`Seat n, …`), crest picker (`Crest style: …`) and tooltips |
| 13 | Sample table | PASS | `app_test` create/remove; `sample_table.json` fictional names, no alcohol |
| 14 | Checklist, analyze, test | FAIL | D1–D4 |

### Builder-declared deviations: rulings
1. **Key gate on app bundles only: ACCEPTED.** `bundleRelease` is the only Play artifact. The gate refuses missing, test-prefixed, malformed and listed keys, and the builder verified it against a stub. At runtime, a release build never activates an `hfpk1test.` key, and with no key codes stay inactive while every feature works. The keyless release APK exists only for CI manifest inspection. Condition: F-20 distribution must use the AAB only. If a release APK is ever distributed, extend the gate to `assembleRelease` first. Small gap, not a defect: the runtime check rejects test keys by prefix only, not by listed fingerprint. The build-time gate covers fingerprints.
2. **PBKDF2-HMAC-SHA256, 600k iterations: ACCEPTED.** The spec explicitly allows "Argon2id (or PBKDF2-HMAC-SHA256 ≥ 600k)". The implementation matches the `cryptography` package (`backup_test`) and runs in an isolate with progress. Device check owed: key-derivation time on a low-end device; the progress dialog cannot be dismissed while it runs.
3. **Founding layouts hidden, not locked; Review codes unlock them: ACCEPTED.** The spec doesn't require a locked teaser. Hiding avoids any "get a code" pressure (HF-6/HF-8), and Review unlocking lets the Play reviewer see everything.
4. **Guard notes name the guest: ACCEPTED.** HF-4's own example already names the guest ("Priya had this on …"). The name is already stored on the device, so this adds no data category. Guard text is never written into card content or exports (grep of `lib/features/cards`), and the app has no network code. Compliance may confirm.
5. **Palette import fix: ACCEPTED** for the app copy. asset-art still owes the generator fix.
6. **Speed/fps not measured: ACCEPTED as owed device checks**, not a pass. Still owed on a device: AC12 cold start < 2 s and 60 fps drag; AC5 menu PDF < 3 s; backup key-derivation time; TalkBack; both themes; 200% font (handoff ask 1).

### Evidence
- `dart format`, `flutter analyze` and `flutter test` were run in a clean worktree of `b0d8ae6` (Flutter at `/home/user/sdk/flutter`). Results: 0 changed, no issues, 45 passed and 0 skipped.
- `gh run view 47732054613` (head `3bf96e4`, workflow_dispatch):
  - Passed: build, release-manifest, emulator-smoke 24 and 34.
  - release-guard failed on exactly two items: `PRIVACY_POLICY_URL is not set` and `release is signed with the debug key` (RP items, expected).
  - Release APK is 63.0 MB (universal APK, three ABIs); the AAB will be split per device.
- QA tests (appendix):
  - `qa_reach_test.dart`: 4/4 pass.
  - `qa_backup_malformed_test.dart`: 1/4 pass. Missing salt → `StateError: type 'Null' is not a subtype of type 'String'`. Bad salt base64 → `StateError: FormatException`. Header is a JSON list → `StateError: … not a subtype of Map`.
- Code reviewed:
  - `lib/main.dart`, `lib/features/data/{folio_controller,folio_store,models}.dart`, `lib/features/guard/guard.dart`, `lib/features/seating/seating.dart`.
  - `lib/features/backup/backup_crypto.dart`, `lib/features/settings/settings_screen.dart`, `lib/features/cards/cards_screen.dart`, `lib/features/common/widgets.dart`, `lib/features/platform/file_export.dart`.
  - `android/app/src/main/kotlin/com/vedroxlabs/host_folio/MainActivity.kt`, `android/app/build.gradle.kts`, the manifest and `res/xml/*`.
- `python3 scripts/validate_repo.py`: passed.

### Defects (owner: flutter-builder unless noted)
1. **D1: Malformed or foreign backup file → uncaught `StateError`, no message.** In `lib/features/backup/backup_crypto.dart` `_decrypt`, these escape as non-`BackupException` errors: `jsonDecode(...) as Map` with a non-map header, `header['salt'] as String` / `header['nonce'] as String` when missing, and `base64Decode` on bad input. `_worker` catches only `BackupException`, so the isolate error comes back as `StateError`. `SettingsScreen._restore` catches only `BackupException`, so the user sees the progress dialog close with no message.
   → Fix:
   - Validate the header inside a `try` and map any `FormatException`/`TypeError` to `BackupException('notABackup')`. Check that the header is a `Map`, that salt and nonce are `String`s, decode to 16 B and 12 B, and that iterations are between 1 and 10,000,000. The upper bound stops a crafted header from pinning the non-dismissable progress dialog for hours.
   - In `_worker`, add `on Object` → `out.send('notABackup')`.
   - In `_restore`, also catch `Object` around `decryptBackup` → `Strings.notABackup`.
   - Add `test/qa_backup_malformed_test.dart` (appendix B); all 4 cases must pass.
2. **D2: SAF I/O on the main thread, unbounded read (crash/ANR risk).** In `MainActivity.onActivityResult`, `openInputStream(uri).readBytes()` and `openOutputStream(uri).write(bytes)` run on the UI thread. `openDocument` accepts `*/*`, so a user can pick a multi-GB video by mistake. `readBytes` can then throw `OutOfMemoryError`, which is not caught by `catch (e: Exception)` and kills the app. A slow provider (Drive, USB) can ANR.
   → Fix:
   - Do the read/write on a background executor and post `result.success`/`result.error` back to the main thread.
   - Before reading, query `OpenableColumns.SIZE`. Refuse files over a cap (e.g. 50 MB; backups are KB–MB) with `result.error("tooLarge", …)`.
   - Catch `Throwable` around the I/O.
3. **D3: Platform-channel errors are not handled in the UI.** `FileExport.saveDocument`/`openDocument` can throw `PlatformException` (`busy`, `io`, and `tooLarge` after D2). `SharePlus.share` can throw too. None of them is caught in `SettingsScreen._backup`, `SettingsScreen._restore` (`openDocument`) or `CardsScreen._export`, so the error goes uncaught and the user gets no feedback.
   → Fix: wrap these calls and show `Strings.notSaved` (save/share) or `Strings.notABackup` (open), or a new "Couldn't open that file." string.
4. **D4: Missing reachability tests for spec screens 4 (Add dish) and 8 (Dish book).**
   → Fix: add `test/qa_reach_test.dart` (appendix A) unchanged; it passes on `3bf96e4` today. It also covers the Add dish guard preview, saving without being blocked, and 2.0x font on Add dish, Dish book, dish page, Monogram and Settings.

Not defects, for other gates:
- **compliance-gate:** rule on `com.vedroxlabs.host_folio.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (AC2). Debug/profile manifests keep Flutter's INTERNET by design.
- **asset-art:** fix the `Cubic` import in the `hf_palette.dart` generator.

### Notes
- On re-test after the fixes, I will re-run the full automated suite and the two QA test files, and re-check CI (build, emulator API 24/34, release-manifest).
- The device checks under deviation 6 stay open after a re-test PASS. They need a physical mid-range device or Firebase Test Lab (once the Founder creates Firebase), and the Orchestrator should track them as a pre-`live` item.
- I could not run `flutter build apk --debug` locally (no Android SDK on the QA host). The debug APK evidence is CI run 47732054613.

### Appendix A: `test/qa_reach_test.dart` (passes 4/4 on 3bf96e4)
```dart
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:host_folio/app/strings.dart';
import 'package:host_folio/app/studio_app.dart';
import 'package:host_folio/features/common/widgets.dart';
import 'package:host_folio/features/data/models.dart';
import 'package:host_folio/features/dinners/dinner_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_base/testing.dart';

import 'support.dart';

Finder _scrollable() => find
    .descendant(
      of: find.byType(Scaffold).last,
      matching: find.byType(Scrollable),
    )
    .first;

void main() {
  setUp(rootBundle.clear);

  void phone(WidgetTester tester, {double text = 1}) {
    tester.view.physicalSize = const Size(360, 640) * 3;
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  for (final scale in [1.0, 2.0]) {
    testWidgets('QA: Add dish shows the guard before confirming and never '
        'blocks (font x$scale)', (tester) async {
      phone(tester, text: scale);
      final c = await tester.runAsync(sampleController);
      await tester.pumpWidget(
        StudioApp(services: fakeStudioBaseServices(), controller: c!),
      );
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('New Year supper'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('New Year supper'));
      await tester.pumpAndSettle();
      final add = find.byTooltip('${Strings.addDish}: ${Strings.courseMain}');
      await tester.scrollUntilVisible(add, 200, scrollable: _scrollable());
      await tester.pumpAndSettle();
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.enterText(find.byType(TextField).first, 'Roast squash soup');
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AddDishSheet),
          matching: find.text('From your notes: Priya had this on 12 Oct 2026'),
        ),
        findsOneWidget,
      );
      await tester.enterText(find.byType(TextField).first, 'Olive tapenade');
      await tester.pumpAndSettle();
      expect(
        find.descendant(
          of: find.byType(AddDishSheet),
          matching: find.textContaining('Mei avoids olives'),
        ),
        findsOneWidget,
      );
      await tester.ensureVisible(find.text(Strings.addToMenu));
      await tester.pumpAndSettle();
      await tester.tap(find.text(Strings.addToMenu));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(
        c.folio.dinners['sample-d3']!.dishKeys,
        contains(dishKey('Olive tapenade')),
      );
    });

    testWidgets('QA: Dish book, a dish page, Monogram and Settings are '
        'reachable (font x$scale)', (tester) async {
      phone(tester, text: scale);
      final c = await tester.runAsync(sampleController);
      await tester.pumpWidget(
        StudioApp(services: fakeStudioBaseServices(), controller: c!),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text(Strings.navDishBook));
      await tester.pumpAndSettle();
      expect(find.text(Strings.dishBookTitle), findsWidgets);
      final tart = find.text('Pear and cardamom tart');
      await tester.scrollUntilVisible(tart, 200, scrollable: _scrollable());
      await tester.ensureVisible(tart);
      await tester.pumpAndSettle();
      await tester.tap(tart);
      await tester.pumpAndSettle();
      expect(
        find.byWidgetPredicate(
          (w) => w is SectionLabel && w.text == Strings.whoHadIt,
        ),
        findsOneWidget,
      );
      await tester.scrollUntilVisible(
        find.textContaining('12 Oct 2026'),
        200,
        scrollable: _scrollable(),
      );
      expect(find.textContaining('12 Oct 2026'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(Strings.monogramTitle));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(Strings.settingsTitle));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
    });
  }
}
```

### Appendix B: `test/qa_backup_malformed_test.dart` (fails 3/4 on 3bf96e4; must pass after D1)
```dart
import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:host_folio/features/backup/backup_crypto.dart';

Uint8List _file(Object header) => Uint8List.fromList([
  ...utf8.encode(backupMagic),
  ...utf8.encode(jsonEncode(header)),
  10,
  ...List.filled(40, 1),
]);

void main() {
  final nonce = base64Encode(List.filled(12, 0));
  final salt = base64Encode(List.filled(16, 0));
  final cases = <String, Object>{
    'missing salt': {
      'kdf': 'pbkdf2-hmac-sha256',
      'iterations': 10,
      'cipher': 'aes-256-gcm',
      'nonce': nonce,
    },
    'bad salt base64': {
      'kdf': 'pbkdf2-hmac-sha256',
      'iterations': 10,
      'salt': '***',
      'cipher': 'aes-256-gcm',
      'nonce': nonce,
    },
    'short nonce': {
      'kdf': 'pbkdf2-hmac-sha256',
      'iterations': 10,
      'salt': salt,
      'cipher': 'aes-256-gcm',
      'nonce': base64Encode(List.filled(3, 0)),
    },
    'header is a list': ['x'],
  };
  for (final e in cases.entries) {
    test('QA: malformed backup (${e.key}) fails as BackupException', () async {
      await expectLater(
        decryptBackup(_file(e.value), 'passphrase'),
        throwsA(isA<BackupException>()),
      );
    });
  }
}
```

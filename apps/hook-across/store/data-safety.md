# Play Data safety answers: Hook Across (`hook-across`)

Author: growth-publisher · Date: 2026-12-03 · Status: **draft (pre-gates)**. The
compliance-gate verifies this file against the merged manifest of the release AAB and the
privacy policy.

Basis:
- **Our code** collects nothing: no accounts, no network calls of our own, no analytics
  backend (studio_core's debug analytics only prints in debug builds; no Firebase). Saved
  pattern bodies are files in the app's private documents folder (`path_provider` 2.1.6, no
  permission); the pattern index, the Glossary filter and the session counter are stored with
  `shared_preferences` 2.5.6 (`pubspec.lock` at 2c905a0).
- **SDKs that send data off the device:** Google Mobile Ads SDK `play-services-ads` 25.5.0
  (via `google_mobile_ads` 9.2.0, from `studio_core`) and Google UMP
  `user-messaging-platform` 4.0.0 (both pinned in `google_mobile_ads` 9.2.0's
  `android/build.gradle` in the pub cache; `google_mobile_ads` 9.2.0 is in `pubspec.lock` at
  2c905a0). Hook Across uses two ad formats from that
  SDK: banner (Your patterns, Glossary) and interstitial (leaving Result after the session's
  2nd or later conversion). **No rewarded ads.**
- **Share in and out uses no plugin and no permission.** `MainActivity.kt` handles an
  `ACTION_SEND` `text/plain` intent filter (intake) and opens an `ACTION_SEND` chooser with
  the converted text (export) over a method channel. Copy and Paste use Flutter's
  `Clipboard` (no permission; Paste reads only on a tap). None of this sends data to us or to
  an SDK.
- SDK data types follow Google's "Google Play data disclosure" page for the Mobile Ads SDK
  (developers.google.com/admob/android/privacy/play-data-disclosure), the same source used
  for our other four apps. Google states that developers are solely responsible for their
  answers. **Re-read that page whenever the SDK version changes.** The compliance-gate should
  confirm that UMP adds no data type beyond those below.

## Section 1: Overview questions

| Question | Answer |
|---|---|
| Does your app collect or share any of the required user data types? | **Yes** (through the Google Mobile Ads SDK) |
| Is all of the user data collected by your app encrypted in transit? | **Yes** (Google: TLS for Mobile Ads SDK traffic) |
| Do you provide a way for users to request that their data is deleted? | **No.** We hold no user data. Ad data is held by Google; users can reset or delete the advertising ID and use Google's tools. The privacy policy says this and offers the support email. (The compliance-gate may switch this to "Yes" with the support email once #7 exists; it must match the policy either way.) |
| Does your app allow users to create an account? | **No** |
| Independent security review | Not done (optional) |
| Committed to Play Families Policy | **No** (not in Families; declared target audience 16+) |

## Section 2: Data types (Collected **and** Shared, recipient Google)

| Play category → data type | Collected | Shared | Processed ephemerally? | Required or optional | Purposes |
|---|---|---|---|---|---|
| **Location** → Approximate location (from IP address) | Yes | Yes | No | Required | Advertising or marketing; Analytics; Fraud prevention, security and compliance |
| **App activity** → App interactions (launches, taps, ad views) | Yes | Yes | No | Required | Advertising or marketing; Analytics; Fraud prevention, security and compliance |
| **App info and performance** → Crash logs | Yes | Yes | No | Required | Analytics; Fraud prevention, security and compliance; Advertising or marketing |
| **App info and performance** → Diagnostics (launch time, hang rate, energy use) | Yes | Yes | No | Required | Analytics; Fraud prevention, security and compliance; Advertising or marketing |
| **Device or other IDs** → Advertising ID, app set ID (and IDs related to signed-in accounts, where applicable) | Yes | Yes | No | Required | Advertising or marketing; Analytics; Fraud prevention, security and compliance |

Notes:
- "Required" is the conservative answer: outside consent regions users cannot switch this
  SDK collection off inside the App once ads are active (after the first session). In
  EEA/UK/CH no ad is requested until the UMP step has completed; in US states with a
  published US-states message, users can opt out of sale/sharing via Settings → Privacy
  options (restricted data processing), but basic ad serving data is still collected.
- Google lists the purposes for the SDK as a whole, so every purpose is declared for every
  type.
- Approximate location is declared although the App requests no location permission (IP-based
  estimate by the SDK).
- "Shared" is answered **Yes** for all types. This is consistent with the privacy policy's
  US-state section, which does not claim that no sale/sharing takes place.
- The SDK may initialise during the first session (consent and ad bootstrap run at start-up),
  even though no ad is requested or shown then. The declaration does not depend on it.

## Not collected or shared

| Category | Why not |
|---|---|
| Personal info (name, email, user IDs, address, phone, etc.) | No accounts. Pattern titles are typed or taken from the pattern's first line and stay on the device. Signed-in-account identifiers the SDK may read are covered by "Device or other IDs" (compliance-gate to confirm the mapping, as for the other apps). |
| **App activity → Other user-generated content** (pattern text pasted, shared in, converted, saved) | **Not collected or shared by us.** Pattern text is processed on the device and stored only in app-private storage when the user taps Save. No developer or SDK server receives it; our code passes nothing from it to the ads SDK. Play defines "collected" as transmitted off the device, so on-device processing and storage is not collection. |
| **Messages / Files and docs** (converted text sent with Share or Copy) | **Not collected or shared by us.** Share is a user-initiated action: the App hands the converted text to the Android share sheet and the user picks the destination; Copy puts it on the system clipboard. Play's guidance treats data that the user transfers to another app through such an action, where they expect it, as not "shared". The compliance-gate should confirm this reading; if it disagrees, the type to add is "App activity → Other user-generated content", optional, purpose "App functionality". |
| Precise location | No location permission. |
| Financial info (including purchase history) | No in-app purchases. |
| Health and fitness, Audio, Photos and videos, Calendar, Contacts | Not accessed. No camera, photo or file import. |
| Web browsing | The App shows no web content. Text shared in from a browser is whatever the user shares (selected text, or a page address if they share a whole page); it is treated like pasted text and stays on the device. The policy link opens the external browser via `url_launcher`. |
| App activity → In-app search history (Glossary search), Installed apps, Other actions | Not collected. The Glossary search runs on the device and is not stored. |

## Local-only data (never leaves the device through our code)

| Data | Where | Removed by |
|---|---|---|
| Saved patterns (up to 100): original text, converted text, changes (terms changed or left as written, with rules), detection result, direction, title, date | One file per pattern in the app's private documents folder (`patterns/`, via `path_provider`) | Delete on Your patterns; clear storage; uninstall |
| Pattern index: id, title, direction, date saved, changed and ambiguous counts | `shared_preferences` key `hook_across.index` | Delete on Your patterns; clear storage; uninstall |
| Legacy pattern bodies (builds before QA D4 only; migrated to files and removed on first launch) | `shared_preferences` keys `hook_across.pattern.*` | Migrated automatically |
| Setting: Glossary filter | `hook_across.glossary_filter` | Clear storage; uninstall |
| Session count (no ads in the first session) | `studio.session_count` | Clear storage; uninstall |
| Unsaved text in the Detect field | Memory only | Leaving the screen; closing the App |
| UMP consent state | Stored on device by the UMP SDK | Settings → Privacy options (where shown); clear storage; uninstall |

**Android Auto Backup:** the manifest (`android/app/src/main/AndroidManifest.xml`) does not
set `android:allowBackup` or backup rules, so Auto Backup is on by default. The data above,
**including the saved pattern files** in the documents folder, can be included in the user's
own Google backup and restored to a new device. This is user-controlled OS backup, not
collection by us; it is disclosed in the privacy policy ("Android backup"). If the
compliance-gate prefers to exclude pattern text, the fix is a manifest change by
`flutter-builder` (`android:allowBackup="false"`, or `dataExtractionRules` /
`fullBackupContent` excluding `app_flutter/patterns/`), after which the policy paragraph must
be updated. This draft does not change app code.

## Must stay consistent with
- `store/privacy-policy.md`: same four SDK data groups, no developer collection, pattern text
  processed and stored on the device in app-private files, share in and out through the
  system share sheet, Copy and Paste through the clipboard on a tap only, Android backup,
  deletion routes, US-state sale/share wording, the two ad formats (no rewarded) and "nothing
  in the first session".
- Manifest permissions on the release build: app-ci run 47200290668 at 2c905a0, job
  "release-manifest (hook-across)" (144589897689, success), `apkanalyzer manifest
  permissions` on `app-release.apk` (54.2 MB):
  `com.google.android.gms.permission.AD_ID`, `android.permission.INTERNET`,
  `android.permission.FOREGROUND_SERVICE`,
  `com.vedroxlabs.hook_across.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`,
  `android.permission.ACCESS_NETWORK_STATE`, `android.permission.WAKE_LOCK`,
  `android.permission.ACCESS_ADSERVICES_AD_ID`, `android.permission.ACCESS_ADSERVICES_ATTRIBUTION`,
  `android.permission.ACCESS_ADSERVICES_TOPICS`.
  All are merged from the Google SDKs and AndroidX; the app's own manifest declares none
  (its only additions are the `SEND` `text/plain` intent filter and `singleTask` launch mode,
  neither of which needs a permission). None is a sensitive or runtime permission. This
  matches `gates/qa.md` (AC6, "the same 9 SDK-merged permissions as attempts 1 and 2") and is
  the same set as our other four apps. The run's overall result is "failure" only because
  the release-guard job fails by design until accounts exist (QA notes, job 144589897675);
  the release-manifest job itself succeeded.
  Source note: the release-manifest artifact (id 15771983823) zip download redirects to a
  blob-storage host that the egress proxy here refuses. The list above was read from the job
  log (`gh api …/actions/jobs/144589897689/logs`, "== Permissions (hook-across release APK)
  =="), where the same step prints the artifact's `manifest-permissions.txt` verbatim.
  Re-confirm on the signed AAB.

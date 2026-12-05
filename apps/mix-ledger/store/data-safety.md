# Play Data safety answers: Soup Count (`mix-ledger`)

Author: growth-publisher · Date: 2026-12-05 · Status: **draft (pre-gates)**. The
compliance-gate verifies this file against the merged manifest of the release AAB and the
privacy policy.

Basis:
- **Our code** collects nothing: no accounts, no network calls of our own, no analytics
  backend (studio_core's debug analytics only prints in debug builds; no Firebase). The batch
  records (batches, runs, clip tests) is one JSON file, `ledger.json`, in the app-private support
  folder (`path_provider` 2.1.6 `getApplicationSupportDirectory`, no permission). Settings and
  the session counter are stored with `shared_preferences` 2.5.6 (`pubspec.lock`).
- **SDKs that send data off the device:** Google Mobile Ads SDK `play-services-ads` 25.5.0
  (via `google_mobile_ads` 9.2.0, from `studio_core`) and Google UMP
  `user-messaging-platform` 4.0.0 (both pinned in `google_mobile_ads` 9.2.0's
  `android/build.gradle` in the pub cache; `google_mobile_ads` 9.2.0 is in `pubspec.lock`).
  Soup Count uses two ad formats from that SDK: banner (end of Batches, Mix calculator) and
  interstitial (leaving Batch detail after a run or clip test was saved in that visit, ≥ 90 s
  apart). **No rewarded ads.** Nothing in the first session.
- **No reminders in v1.** `AppConfig.dumpRemindersEnabled = false`; production `main.dart`
  passes no reminder scheduler, and the app adds no `POST_NOTIFICATIONS` or
  `RECEIVE_BOOT_COMPLETED` permission (QA: merged release manifest, 9 SDK-merged
  permissions only). The `mix_ledger.notifications_asked` preference is therefore never
  written in v1.
- **No share, copy, paste, import or export** features. The App reads no clipboard and opens
  no files.
- SDK data types follow Google's "Google Play data disclosure" page for the Mobile Ads SDK
  (developers.google.com/admob/android/privacy/play-data-disclosure), the same source used
  for our other apps. Google states that developers are solely responsible for their answers.
  **Re-read that page whenever the SDK version changes.** The compliance-gate should confirm
  that UMP adds no data type beyond those below.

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
- "Shared" is answered **Yes** for all types, consistent with the privacy policy's US-state
  section, which does not claim that no sale/sharing takes place.
- The SDK may initialise during the first session (consent and ad bootstrap run at start-up),
  even though no ad is requested or shown then. The declaration does not depend on it.

## Not collected or shared

| Category | Why not |
|---|---|
| Personal info (name, email, user IDs, address, phone, etc.) | No accounts. Batch labels and notes are free text typed by the user and stay on the device. Signed-in-account identifiers the SDK may read are covered by "Device or other IDs" (compliance-gate to confirm the mapping, as for the other apps). |
| **App activity → Other user-generated content** (labels, run notes, temperature notes, counts, clip times) | **Not collected or shared.** Stored only in app-private storage; no developer or SDK server receives it; our code passes nothing from it to the ads SDK. Play defines "collected" as transmitted off the device. |
| Messages, Files and docs | No share, export, import or clipboard features. |
| Precise location | No location permission. |
| Financial info (including purchase history) | No in-app purchases. |
| Health and fitness, Audio, Photos and videos, Calendar, Contacts | Not accessed. No camera, microphone or file access. |
| Web browsing | The App shows no web content. The privacy-policy link opens the external browser via `url_launcher`. |
| App activity → In-app search history, Installed apps, Other actions | Not collected. The App has no search. |

## Local-only data (never leaves the device through our code)

| Data | Where | Removed by |
|---|---|---|
| Batch records: batches (type, label, mixed date, volume, one-shot, capacity, shelf life, base time, reuse rule, temperature note, dumped date), runs (date, format lines, roll equivalents, time, replenish amount, note), clip tests (date, clearing time, multiplier) | `ledger.json` in the app-private support folder (`path_provider`); a `ledger.json.bad` copy only if the file was ever unreadable | Delete batch / delete run in the App; clear storage; uninstall |
| Setting: format equivalents table (incl. custom formats) | `shared_preferences` key `mix_ledger.formats` | Reset to defaults; clear storage; uninstall |
| Setting: default clip multiplier | `mix_ledger.clip_multiplier` | Clear storage; uninstall |
| Notification-asked flag (unused in v1) | `mix_ledger.notifications_asked` (never written in v1) | Clear storage; uninstall |
| Session count (no ads in the first session) | `studio.session_count` | Clear storage; uninstall |
| Unsaved editor, Log a run and clip-test input; stopwatch state | Memory only | Leaving the screen; closing the App |
| UMP consent state | Stored on device by the UMP SDK | Settings → Privacy options (where shown); clear storage; uninstall |

**Android Auto Backup:** the manifest (`android/app/src/main/AndroidManifest.xml`) does not
set `android:allowBackup` or backup rules, so Auto Backup is on by default. The data above,
including `ledger.json`, can be included in the user's own Google backup and restored to a new
device. This is user-controlled OS backup, not collection by us; it is disclosed in the
privacy policy ("Android backup").

## Must stay consistent with
- `store/privacy-policy.md`: same four SDK data groups, no developer collection, batch records stored
  on the device in app-private storage, no notification permission in v1, Android backup,
  deletion routes, US-state sale/share wording, the two ad formats (no rewarded) and "nothing
  in the first session".
- Manifest permissions on the release build: app-ci run 47532258343 at d6bfafc, job
  "release-manifest" (145711895492), as recorded in `gates/qa.md`:
  `com.google.android.gms.permission.AD_ID`, `android.permission.INTERNET`,
  `android.permission.FOREGROUND_SERVICE`,
  `com.vedroxlabs.mix_ledger.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`,
  `android.permission.ACCESS_NETWORK_STATE`, `android.permission.WAKE_LOCK`,
  `android.permission.ACCESS_ADSERVICES_AD_ID`, `android.permission.ACCESS_ADSERVICES_ATTRIBUTION`,
  `android.permission.ACCESS_ADSERVICES_TOPICS`.
  All are merged from the Google SDKs and AndroidX; the app's own manifest declares none. None
  is a sensitive or runtime permission. Same set as hook-across and yarn-runway. Re-confirm on
  the signed AAB.
- If dump reminders are enabled in a later version: add `POST_NOTIFICATIONS` and
  `RECEIVE_BOOT_COMPLETED` to the list above, write the notifications-asked flag into the
  local-only table as used, and update the privacy policy. No new Play data type is expected
  (local notifications are not collection), but the compliance-gate must re-check.

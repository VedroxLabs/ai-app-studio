# Play Data safety answers: Needle Hour (`pinhole-bench`)

Author: growth-publisher · Date: 2026-12-05 · Status: **draft (pre-gates)**. The
compliance-gate verifies this file against the merged manifest of the release AAB and the
privacy policy.

Basis:
- **Our code** collects nothing: no accounts, no network calls of our own, no analytics
  backend (studio_core's debug analytics only prints in debug builds; no Firebase). Cameras,
  films, countdown frames and solargraphy cards are one JSON file, `needle_hour.json`, in the
  app-private documents folder (`path_provider` 2.1.6 `getApplicationDocumentsDirectory`, no
  permission), written via a `needle_hour.json.tmp` file and renamed. The App's own code stores
  nothing in `shared_preferences` 2.5.6; studio_core keeps the session counter there.
- **SDKs that send data off the device:** Google Mobile Ads SDK `play-services-ads` 25.5.0
  (via `google_mobile_ads` 9.2.0, from `studio_core`) and Google UMP
  `user-messaging-platform` 4.0.0 (both pinned in `google_mobile_ads` 9.2.0's
  `android/build.gradle` in the pub cache; `google_mobile_ads` 9.2.0 is in `pubspec.lock`).
  Needle Hour uses two ad formats from that SDK: banner (end of Cameras, below the Designer
  result, end of Films) and interstitial (leaving Countdown after ≥ 1 completed frame, never
  while a frame runs, ≥ 90 s apart). **No rewarded ads.** Nothing in the first session.
- **Local reminders** (`flutter_local_notifications` 22.3.3, BSD-3-Clause): one inexact local
  notification per solargraphy card at 09:00 on its planned end date, only when the user
  switches the reminder on. The plugin keeps scheduled notifications (id, time, title "Time to
  take down <card label>", fixed body text) in its own app-private `SharedPreferences` file
  (`scheduled_notifications`) so its boot receiver can reschedule them. Nothing goes to a
  server: local notifications are not "collection" under Play's definition (data transmitted
  off the device). No push service, no Firebase Cloud Messaging.
- **Permissions the App adds** (approved 2026-12-05, `studio/decisions/log.md`, matrix row 13):
  `POST_NOTIFICATIONS` (runtime on Android 13+, requested on the first reminder toggle),
  `RECEIVE_BOOT_COMPLETED` (plugin's `ScheduledNotificationBootReceiver`, not exported),
  `VIBRATE` (countdown cues at T−10 s for exposures ≥ 30 s and at 0). None of these maps to a
  Play data type. Keep-screen-on uses `FLAG_KEEP_SCREEN_ON` (no `WAKE_LOCK` from the App).
- **No camera, microphone or location access.** Solargraphy "place" is typed text; there is no
  GPS. No share, copy-out, import or export features; the App opens no files.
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
| Personal info (name, email, user IDs, address, phone, etc.) | No accounts. Camera, film and card names, places and notes are free text typed by the user and stay on the device. Signed-in-account identifiers the SDK may read are covered by "Device or other IDs" (compliance-gate to confirm the mapping, as for the other apps). |
| **App activity → Other user-generated content** (camera and film data, frame notes, solargraphy cards and place text) | **Not collected or shared.** Stored only in app-private storage; no developer or SDK server receives it; our code passes nothing from it to the ads SDK. Reminder titles containing a card label are shown by the local notification system on the same phone only. |
| Messages (including notifications) | The App receives no messages and uses no push service. Its local reminders are created and shown on the device. |
| Files and docs | No share, export, import or file access. |
| Precise location | No location permission; "place" is typed text. |
| Financial info (including purchase history) | No in-app purchases. |
| Photos and videos | No camera access; the App takes and reads no photos. Pinhole exposures happen on the user's own film camera. |
| Health and fitness, Audio, Calendar, Contacts | Not accessed. No microphone, calendar or contacts access (the end date is stored in the App, not in a calendar). |
| Web browsing | The App shows no web content. The privacy-policy link opens the external browser via `url_launcher`. |
| App activity → In-app search history, Installed apps, Other actions | Not collected. The App has no search. |

## Local-only data (never leaves the device through our code)

| Data | Where | Removed by |
|---|---|---|
| Cameras (name, focal length, format id, width/height, constant kind and value, mode, measured Ø, thickness) | `needle_hour.json` in the app-private documents folder (`path_provider`) | Delete camera; clear storage; uninstall |
| Films (name, ISO, reciprocity model and values) | `needle_hour.json` | Delete film; clear storage; uninstall |
| Countdown frames (camera and film name, seconds, note, end time of a running frame, completed flag) | `needle_hour.json` | Remove frame; clear storage; uninstall |
| Solargraphy cards (label, start date, typed place, planned end date, reminder flag, note) | `needle_hour.json` | Delete card; clear storage; uninstall |
| Scheduled reminders (id, time, title with the card label, fixed body) | `flutter_local_notifications`' app-private `SharedPreferences` file and Android's alarm/notification system | Reminder off or delete card (cancels); clear storage; uninstall |
| Session count (no ads in the first session) | `shared_preferences` key `studio.session_count` (studio_core) | Clear storage; uninstall |
| Unsaved Designer, Exposure and editor input | Memory only | Leaving the screen; closing the App |
| UMP consent state | Stored on device by the UMP SDK | Settings → Privacy options (where shown); clear storage; uninstall |

**Android Auto Backup:** the manifest (`android/app/src/main/AndroidManifest.xml`) does not
set `android:allowBackup` or backup rules, so Auto Backup is on by default. The data above,
including `needle_hour.json`, can be included in the user's own Google backup and restored to a
new device. This is user-controlled OS backup, not collection by us; it is disclosed in the
privacy policy ("Android backup"). Restored reminders: the plugin's stored schedule may be
restored with the backup; compliance-gate may ask flutter-builder whether to exclude it.

## Must stay consistent with
- `store/privacy-policy.md`: same four SDK data groups, no developer collection, App data
  stored on the device in app-private storage, the three app permissions and what each does,
  local reminders, Android backup, deletion routes, US-state sale/share wording, the two ad
  formats (no rewarded) and "nothing in the first session".
- Manifest permissions on the release build: app-ci run 47558491093 at 2ed5391, job
  "release-manifest" (145794181567), as recorded in `gates/qa.md`, 12 permissions:
  - 9 merged from the Google SDKs and AndroidX (same baseline as hook-across, yarn-runway and
    mix-ledger): `com.google.android.gms.permission.AD_ID`, `android.permission.INTERNET`,
    `android.permission.FOREGROUND_SERVICE`, `android.permission.ACCESS_NETWORK_STATE`,
    `android.permission.WAKE_LOCK`, `android.permission.ACCESS_ADSERVICES_AD_ID`,
    `android.permission.ACCESS_ADSERVICES_ATTRIBUTION`,
    `android.permission.ACCESS_ADSERVICES_TOPICS`,
    `com.vedroxlabs.pinhole_bench.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`;
  - 3 declared by the App (approved, matrix row 13): `android.permission.POST_NOTIFICATIONS`,
    `android.permission.RECEIVE_BOOT_COMPLETED`, `android.permission.VIBRATE`.
  - Absent: exact alarm (`SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`), `CAMERA`, `RECORD_AUDIO`,
    every location permission. Only `POST_NOTIFICATIONS` is a runtime permission; none needs a
    Play permissions declaration form. Re-confirm on the signed AAB.

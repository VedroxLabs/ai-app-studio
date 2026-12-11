# Play Data safety answers: Yarn Runway (`yarn-runway`)

Author: growth-publisher · Date: 2026-12-02 · Status: **draft (pre-gates)**. The
compliance-gate verifies this file against the merged manifest of the release AAB and the
privacy policy.

Basis:
- **Our code** collects nothing: no accounts, no network calls of our own, no analytics
  backend (studio_core's debug analytics only prints in debug builds; no Firebase). Checks,
  readings, settings and the session counter are stored locally with `shared_preferences`.
- **SDKs that send data off the device:** Google Mobile Ads SDK `play-services-ads` 25.5.0
  (via `google_mobile_ads` 9.2.0, from `studio_core`) and Google UMP
  `user-messaging-platform` 4.0.0.
- SDK data types follow Google's "Google Play data disclosure" page for the Mobile Ads SDK
  (developers.google.com/admob/android/privacy/play-data-disclosure), the same source used for
  `shaping-steps` on 2026-12-02. Google states that developers are solely responsible for
  their answers. **Re-read that page whenever the SDK version changes.** The compliance-gate
  should confirm that UMP adds no data type beyond those below.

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
  SDK collection off inside the App. In EEA/UK/CH no ad is requested until the UMP step has
  completed; in US states with a published US-states message, users can opt out of
  sale/sharing via Settings → Privacy options (restricted data processing), but basic ad
  serving data is still collected.
- Google lists the purposes for the SDK as a whole, so every purpose is declared for every
  type.
- Approximate location is declared although the App requests no location permission (IP-based
  estimate by the SDK).
- "Shared" is answered **Yes** for all types. This is consistent with the privacy policy's
  US-state section, which does not claim that no sale/sharing takes place.

## Not collected or shared

| Category | Why not |
|---|---|
| Personal info (name, email, user IDs, address, phone, etc.) | No accounts and nothing typed leaves the device. Project and colour names stay local. Signed-in-account identifiers the SDK may read are covered by "Device or other IDs" (compliance-gate to confirm the mapping, as for shaping-steps). |
| Precise location | No location permission. |
| Financial info, Health and fitness, Messages, Photos and videos, Audio, Files and docs, Calendar, Contacts | Not accessed. |
| Web browsing | No web content in the App; the policy link opens the external browser via `url_launcher`. |
| App activity → In-app search history, Installed apps, Other user-generated content, Other actions | Not collected. Weights and names are typed in but stored only on the device. |

## Local-only data (never leaves the device through our code)

| Data | Where | Removed by |
|---|---|---|
| Runway checks: name, kind (rows/rounds), colours with weights and optional names, rows to go, rows done, shaping, margin, re-weigh count | `shared_preferences` key `yarn_runway.projects` | Delete button on the home screen; clear storage; uninstall |
| Settings: weight unit, length unit, bind-off allowance | `yarn_runway.weight_unit`, `yarn_runway.length_unit`, `yarn_runway.bind_off_rows` | Clear storage; uninstall |
| Session count (no ads in first session) | `studio.session_count` | Clear storage; uninstall |
| UMP consent state | Stored on device by the UMP SDK | Settings → Privacy options (where shown); clear storage; uninstall |

**Android Auto Backup:** the manifest does not set `android:allowBackup` or backup rules, so
Auto Backup is on by default and the data above can be included in the user's own Google
backup and restored to a new device. This is user-controlled OS backup, not collection by us;
it is disclosed in the privacy policy ("Android backup"). If the compliance-gate prefers to
exclude it, the fix is a manifest change by `flutter-builder` (`android:allowBackup="false"`
or `dataExtractionRules` / `fullBackupContent`), after which the policy paragraph must be
updated. This draft does not change app code.

## Must stay consistent with
- `store/privacy-policy.md`: same four SDK data groups, no developer collection, local
  storage, Android backup, deletion routes, US-state sale/share wording.
- Manifest permissions on the release build, verified in `gates/qa.md` (app-ci run
  46812203876, CI job 143225026412): `INTERNET`, `ACCESS_NETWORK_STATE`, `WAKE_LOCK`,
  `FOREGROUND_SERVICE`, `com.google.android.gms.permission.AD_ID`,
  `android.permission.ACCESS_ADSERVICES_AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION`,
  `ACCESS_ADSERVICES_TOPICS` and `<applicationId>.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`.
  All are merged from the Google SDKs and AndroidX; the app declares none.
  Re-confirm on the signed AAB.

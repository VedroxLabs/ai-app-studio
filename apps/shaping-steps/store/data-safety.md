# Play Data safety answers: Shaping Steps (`shaping-steps`)

Author: growth-publisher · Date: 2026-12-02 · Status: **draft (pre-gates)**. The
compliance-gate verifies this file against the merged manifest and checklist items 14 and 31.

Basis:
- **Our code** collects nothing. There are no accounts, no network calls of our own and no
  analytics backend. `studio_core`'s `DebugAnalyticsService` only prints in debug builds,
  and no Firebase is included. Plans, progress, settings and the session counter are
  stored locally in `shared_preferences`.
- **Third-party SDKs that send data off the device:** Google Mobile Ads SDK
  `play-services-ads` 25.5.0 (via `google_mobile_ads` 9.2.0) and Google UMP
  `user-messaging-platform` 4.0.0.
- The SDK data below follows Google's "Google Play data disclosure" page for the Mobile Ads
  SDK, version 25.5.0 (developers.google.com/admob/android/privacy/play-data-disclosure,
  read 2026-12-02). Google states that developers are solely responsible for their answers.
  **Re-read that page whenever the SDK version changes.** Google publishes no separate UMP
  disclosure. Compliance-gate attempt 1 found that UMP adds no data type beyond those
  listed here.

## Section 1: Overview questions

| Question | Answer |
|---|---|
| Does your app collect or share any of the required user data types? | **Yes** (through the Google Mobile Ads SDK) |
| Is all of the user data collected by your app encrypted in transit? | **Yes** (Google: TLS for all Mobile Ads SDK data) |
| Do you provide a way for users to request that their data is deleted? | **No.** We hold no user data. The ad data is held by Google, and users can reset or delete their advertising ID in Android settings. The privacy policy explains this and offers the support email for help. (The compliance-gate may switch this to "Yes" with the support email once #7 exists. Either way, it must match the policy.) |
| Does your app allow users to create an account? | **No** |
| Independent security review | Not done (optional) |
| Committed to Play Families Policy | **No** (not in Families; declared target audience 16+) |

## Section 2: Data types

Mark these as both **Collected** and **Shared**. Google's disclosure says the SDK
"automatically collects and shares" them, and the data goes to Google, a third party, not
to us.

| Play category → data type | Collected | Shared | Processed ephemerally? | Required or optional | Purposes |
|---|---|---|---|---|---|
| **Location** → Approximate location (from IP address) | Yes | Yes | No | Required | Advertising or marketing; Analytics; Fraud prevention, security and compliance |
| **App activity** → App interactions (app launch, taps, ad/video views) | Yes | Yes | No | Required | Advertising or marketing; Analytics; Fraud prevention, security and compliance |
| **App info and performance** → Crash logs | Yes | Yes | No | Required | Analytics; Fraud prevention, security and compliance; Advertising or marketing |
| **App info and performance** → Diagnostics (launch time, hang rate, energy use) | Yes | Yes | No | Required | Analytics; Fraud prevention, security and compliance; Advertising or marketing |
| **Device or other IDs** → Device or other IDs (Android advertising ID, app set ID) | Yes | Yes | No | Required | Advertising or marketing; Analytics; Fraud prevention, security and compliance |

Notes on these answers:
- "Required" is used because users cannot opt out of this SDK collection inside the App
  outside consent regions. In EEA/UK/CH, ads (and so this collection) only start after the
  UMP consent flow has completed; declining personalised ads can still result in limited
  ads, so collection remains 'Required'. (US-state opt-out through Privacy options limits
  Google's use of the data, restricted data processing, but does not stop collection.)
- Google's disclosure lists all three purposes for the SDK as a whole, not per data type. So
  every purpose is declared for every type, which is also conservative.
- Approximate location is declared even though the App requests no location permission.
  Google says the SDK uses the IP address to estimate general location.

## Data types NOT collected or shared

| Category | Why not |
|---|---|
| Personal info (name, email, user IDs, address, phone, etc.) | No accounts and no forms that leave the device. Plan names stay local. *If a signed-in Google account is present on the device, Google's page says the SDK may collect "other identifiers related to signed-in accounts". That is covered by "Device or other IDs" above, not by Personal info. The compliance-gate should confirm this mapping.* |
| Precise location | No location permission. |
| Financial info, Health and fitness, Messages, Photos and videos, Audio, Files and docs, Calendar, Contacts | Not accessed. |
| Web browsing | The App has no web content. The policy link opens the external browser via `url_launcher`. |
| App activity → In-app search history, Installed apps, Other user-generated content, Other actions | Not collected. Plans are typed in, but they are stored only on the device. |

## Local-only data (not "collected" under Play's definition: never leaves the device)

| Data | Where | Deleted by |
|---|---|---|
| Plans (numbers, mode, craft, fabric, optional plan name) and progress | `shared_preferences` key `shaping_steps.plans` | Delete plan in the App, or uninstall |
| Settings: terminology (US/UK), keep screen on | `shaping_steps.terminology`, `shaping_steps.keep_screen_on` | Uninstall |
| Session count (no ads in first session) | `studio.session_count` | Uninstall |
| UMP consent state (privacy choices) | Stored on device by the UMP SDK | Settings → Privacy options to change; uninstall |

**Android Auto Backup:** `android:allowBackup` is unset, so local prefs can go into the
user's own Google backup. Compliance-gate attempt 1 accepted this (not developer
collection). The privacy policy discloses it.

## Must stay consistent with
- `store/privacy-policy.md`: same four SDK data types, no developer collection, local
  storage, deletion route, consent wording (declining personalised ads can still mean limited
  ads), and the US-state sale/share section (HUMAN REVIEW REQUIRED).
- Manifest permissions, **verified** from the release APK merged manifest (`apkanalyzer
  manifest permissions`, CI run 46811267813, job `release-manifest (shaping-steps)`, sha
  d5d1d6e; recorded in `gates/qa.md` "Release manifest"). There are 9 permissions, all merged
  from libraries (Google Mobile Ads / Play services and their androidx dependencies), and
  none declared by the app:
  `com.google.android.gms.permission.AD_ID`,
  `com.vedroxlabs.shaping_steps.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (androidx.core
  signature permission), `android.permission.INTERNET`,
  `android.permission.FOREGROUND_SERVICE`, `android.permission.ACCESS_NETWORK_STATE`,
  `android.permission.WAKE_LOCK`, `android.permission.ACCESS_ADSERVICES_AD_ID`,
  `android.permission.ACCESS_ADSERVICES_ATTRIBUTION`,
  `android.permission.ACCESS_ADSERVICES_TOPICS`. There are no typed `FOREGROUND_SERVICE_*`
  permissions, and no `foregroundServiceType` appears anywhere in the merged manifest. None
  of these change the Data safety answers above (compliance attempt 2, RP-10). Re-verify
  when the SDK versions change.

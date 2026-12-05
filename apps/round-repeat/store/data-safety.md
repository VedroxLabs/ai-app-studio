# Play Data safety answers: Round Repeat (`round-repeat`)

Author: growth-publisher · Date: 2026-12-03 · Status: **draft (pre-gates)**. The
compliance-gate verifies this file against the merged manifest of the release AAB and the
privacy policy.

Basis:
- **Our code** collects nothing: no accounts, no network calls of our own, no analytics
  backend (studio_core's debug analytics only prints in debug builds; no Firebase). Designs,
  the units setting and the session counter are stored locally with `shared_preferences`.
- **SDKs that send data off the device:** Google Mobile Ads SDK `play-services-ads` 25.5.0
  (via `google_mobile_ads` 9.2.0, from `studio_core`; `pubspec.lock` at e611cdc) and Google
  UMP `user-messaging-platform` 4.0.0. Round Repeat uses two ad formats from that SDK:
  banner (Designs, Band stack, Fit, Library) and interstitial (leaving the Seam view after
  an export). **No rewarded ads.**
- **share_plus 13.3.1** (PNG export) sends nothing anywhere by itself. It writes the PNG to
  the app's cache (`cache/share_plus/`, served by its non-exported `ShareFileProvider` with
  per-share URI grants) and opens the system share sheet. It adds no `uses-permission`
  (QA AC6: library manifest in the pub cache, and the merged release manifest).
- SDK data types follow Google's "Google Play data disclosure" page for the Mobile Ads SDK
  (developers.google.com/admob/android/privacy/play-data-disclosure), the same source used for
  `shaping-steps`, `yarn-runway` and our colourwork puzzle game. Google states that developers are solely
  responsible for their answers. **Re-read that page whenever the SDK version changes.** The
  compliance-gate should confirm that UMP adds no data type beyond those below.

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
| Personal info (name, email, user IDs, address, phone, etc.) | No accounts. Design and band names are typed by the user but stay on the device (they also form the exported file name, which goes only where the user sends it; see below). Signed-in-account identifiers the SDK may read are covered by "Device or other IDs" (compliance-gate to confirm the mapping, as for the other apps). |
| **Photos and videos / Files and docs** (exported PNG chart) | **Not collected or shared by us.** The export is a user-initiated action: the App renders the chart locally, hands the file to the Android share sheet, and the user picks the destination. No developer or SDK server receives it. Play's guidance treats data that the user transfers to another app through such an action, where they expect it, as not "shared". The compliance-gate should confirm this reading; if it disagrees, the type to add is "Files and docs → Files and docs", optional, purpose "App functionality". |
| Precise location | No location permission. |
| Financial info (including purchase history) | No in-app purchases. |
| Health and fitness, Messages, Audio, Calendar, Contacts | Not accessed. No camera or photo import. |
| Web browsing | No web content in the App; the policy link opens the external browser via `url_launcher`. |
| App activity → In-app search history, Installed apps, Other user-generated content, Other actions | Not collected. Designs are stored only on the device. |

## Local-only data (never leaves the device through our code)

| Data | Where | Removed by |
|---|---|---|
| Designs (up to 50): name, bands (name, width, rows, cells, seam-filler flag), palette, target mode, target stitches, circumference, stitches and rows per 10 cm, chosen count, last-changed time | `shared_preferences` key `round_repeat.designs` | Delete on the Designs screen; clear storage; uninstall |
| Setting: circumference units (cm/in) | `round_repeat.unit` | Clear storage; uninstall |
| Session count (no ads in the first session) | `studio.session_count` | Clear storage; uninstall |
| Exported PNG (temporary) | App cache, `cache/share_plus/` (share_plus) | Android cache clearing; clear storage; uninstall |
| UMP consent state | Stored on device by the UMP SDK | Settings → Privacy options (where shown); clear storage; uninstall |

**Android Auto Backup:** the manifest (`android/app/src/main/AndroidManifest.xml`) does not
set `android:allowBackup` or backup rules, so Auto Backup is on by default and the data above
(except the cache) can be included in the user's own Google backup and restored to a new
device. This is user-controlled OS backup, not collection by us; it is disclosed in the
privacy policy ("Android backup"). If the compliance-gate prefers to exclude it, the fix is a
manifest change by `flutter-builder` (`android:allowBackup="false"` or
`dataExtractionRules` / `fullBackupContent`), after which the policy paragraph must be
updated. This draft does not change app code.

## Must stay consistent with
- `store/privacy-policy.md`: same four SDK data groups, no developer collection, local
  storage, export through the share sheet, Android backup, deletion routes, US-state
  sale/share wording, the two ad formats (no rewarded) and "nothing in the first session".
- Manifest permissions on the release build: app-ci run 47168843235 at c8c4924, job
  "release-manifest (round-repeat)" (144476487018, success), `apkanalyzer manifest
  permissions` on `app-release.apk` (55.0 MB):
  `com.google.android.gms.permission.AD_ID`, `android.permission.INTERNET`,
  `android.permission.FOREGROUND_SERVICE`,
  `com.vedroxlabs.round_repeat.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`,
  `android.permission.ACCESS_NETWORK_STATE`, `android.permission.WAKE_LOCK`,
  `android.permission.ACCESS_ADSERVICES_AD_ID`, `android.permission.ACCESS_ADSERVICES_ATTRIBUTION`,
  `android.permission.ACCESS_ADSERVICES_TOPICS`.
  All are merged from the Google SDKs and AndroidX; the app's own manifest declares none,
  and share_plus adds none (its extra provider and receiver are the components at merged
  manifest lines 146 and 157, both `exported="false"`). None is a sensitive or runtime
  permission. This matches `gates/qa.md` (AC6) and is the same set as our colourwork puzzle game,
  hook-across and shaping-steps.
  Source note: the release-manifest artifact (id 15756967880) zip download redirects to a
  blob-storage host that the egress proxy here refuses. The list above was read from the job
  log (`gh api …/actions/jobs/144476487018/logs`), where the same step prints the artifact's
  `manifest-permissions.txt` verbatim. Re-confirm on the signed AAB.

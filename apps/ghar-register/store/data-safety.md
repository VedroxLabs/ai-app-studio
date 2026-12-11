# Play Data safety answers: Ghar Register (`ghar-register`)

Author: growth-publisher · Date: 2026-12-06 · Status: **draft (pre-gates)**. The
compliance-gate verifies this file against the merged manifest of the release AAB, the
privacy policies (`store/privacy-policy.md`, `store/privacy-policy.hi.md`) and the pre-build
ruling in `gates/compliance-prebuild.md` (GR-10).

Basis:
- **Our code** collects nothing: no accounts, no server, no network code or network packages
  of our own (QA `qa_flow_test` "no network code of our own" scans pubspec and lib), no
  analytics backend (studio_core's `DebugAnalyticsService` only prints in debug builds).
- **The register** (vendors with label, service shape, usual quantity, unit, rate, free leave
  days, short note; daily marks; rate changes; settled months with the vendor's amount and the
  "Paid ✓" label; settings including the optional household name) is stored locally in SQLite
  (`sqflite`, `ghar_register.db` in the app's private storage). Vendor fields are limited by
  GR-3: no phone number, address, photo, ID number, bank/UPI ID or age. Vendor labels can be a
  person's name typed by the user; that name stays on the phone.
- **Leaving the phone:** only (a) the **Hisaab card** PNG and the **year PDF**, written to the
  app cache, handed to the Android system chooser through `share_plus`'s FileProvider and
  deleted afterwards (GR-7, AC6, `app_flow_test` "file removed"), when the user taps Share; and
  (b) **Android Auto Backup** of the app's data to the user's own Google account (GR-8,
  `allowBackup` unset). (a) is a user-initiated transfer to a recipient the user chooses, so it
  is neither collected nor shared under the Data safety rules (pre-build ruling). (b) is
  user-controlled OS backup that we cannot access; it is disclosed in the policy and is not
  "collection" by the developer.
- **SDKs that send data off the device:** Google Mobile Ads SDK `play-services-ads` 25.5.0 and
  Google UMP `user-messaging-platform` 4.0.0 (pinned in `google_mobile_ads` 9.2.0, from
  `studio_core`). Ghar Register uses two ad formats: a **banner** on Aaj and Vendors (after the
  first session, GR-4) and an opt-in **rewarded** ad to make the year PDF, requested only after
  the user taps **Watch ad** on an offer sheet that states the reward (GR-6, QA D1/D2 fixed at
  1c151f4). In the first session, or when consent does not allow ads, the PDF is made with no
  ad. No interstitial. The rewarded format adds no data type: the reward runs on the device.
- **Notifications:** `flutter_local_notifications` schedules a local, inexact daily reminder
  ("आज का रजिस्टर" / "Aaj ka register", no names or amounts) only if the user turns it on
  (off by default, GR-9). Nothing is sent to a push service; no Firebase.
- SDK data types follow Google's "Google Play data disclosure" page for the Mobile Ads SDK
  (developers.google.com/admob/android/privacy/play-data-disclosure), the same source as for
  `apps/yarn-runway/store/data-safety.md` and our other apps (GR-10). Google states that
  developers are solely responsible for their answers. **Re-read that page whenever the SDK
  version changes.**

## Permissions (release manifest, 11)
From the CI `release-manifest` job at 1c151f4 (app-ci run 47640355943, job 146053147274;
unchanged from attempt 1's job 146049288436), recorded in `gates/qa.md`:

| Permission | Declared by | Purpose |
|---|---|---|
| `android.permission.POST_NOTIFICATIONS` | app manifest | Optional daily reminder. Off by default; asked only when the user turns the reminder on, after a Hindi/English explanation (GR-9). Runtime permission on Android 13+ |
| `android.permission.RECEIVE_BOOT_COMPLETED` | app manifest / `flutter_local_notifications` | Restore the reminder after a restart (GR-1). Not a runtime permission |
| `com.google.android.gms.permission.AD_ID` | Google Mobile Ads SDK | Advertising ID for ads |
| `android.permission.INTERNET` | Google Mobile Ads SDK | Ad requests (our code makes none) |
| `android.permission.ACCESS_NETWORK_STATE` | Google Mobile Ads SDK | Ad loading |
| `android.permission.WAKE_LOCK` | Google SDKs / AndroidX (merged) | SDK-internal |
| `android.permission.FOREGROUND_SERVICE` | Google SDKs / AndroidX (merged) | SDK-internal; the app has no service of its own |
| `android.permission.ACCESS_ADSERVICES_AD_ID` | Google Mobile Ads SDK | Privacy Sandbox ad ID |
| `android.permission.ACCESS_ADSERVICES_ATTRIBUTION` | Google Mobile Ads SDK | Privacy Sandbox attribution |
| `android.permission.ACCESS_ADSERVICES_TOPICS` | Google Mobile Ads SDK | Privacy Sandbox topics |
| `com.vedroxlabs.ghar_register.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | AndroidX core (merged) | Internal, protects the app's own dynamic receivers |

`VIBRATE` (from `flutter_local_notifications`) is removed with `tools:node="remove"` (QA AC8).
No contacts, SMS, call log, phone state, camera, location, storage/media, exact-alarm or
`QUERY_ALL_PACKAGES` permission (GR-1). Re-confirm on the signed AAB.

## Section 1: Overview questions

| Question | Answer |
|---|---|
| Does your app collect or share any of the required user data types? | **Yes** (through the Google Mobile Ads SDK only) |
| Is all of the user data collected by your app encrypted in transit? | **Yes** (Google: TLS for Mobile Ads SDK traffic) |
| Do you provide a way for users to request that their data is deleted? | **No.** We hold no user data. The register is deleted on the phone (delete vendor, delete a month, Delete everything, uninstall). Ad data is held by Google; users can reset or delete the advertising ID and use Google's tools. The policies say this and offer the support email. (The compliance-gate may switch this to "Yes" with the support email once #7 exists; it must match the policy either way.) |
| Does your app allow users to create an account? | **No** |
| Independent security review | Not done (optional) |
| Committed to Play Families Policy | **No** (not in Families; declared target audience 18+) |

## Section 2: Data types (Collected **and** Shared, recipient Google)

| Play category → data type | Collected | Shared | Processed ephemerally? | Required or optional | Purposes |
|---|---|---|---|---|---|
| **Location** → Approximate location (from IP address) | Yes | Yes | No | Required | Advertising or marketing; Analytics; Fraud prevention, security and compliance |
| **App activity** → App interactions (launches, taps, ad views) | Yes | Yes | No | Required | Advertising or marketing; Analytics; Fraud prevention, security and compliance |
| **App info and performance** → Crash logs | Yes | Yes | No | Required | Analytics; Fraud prevention, security and compliance; Advertising or marketing |
| **App info and performance** → Diagnostics (launch time, hang rate, energy use) | Yes | Yes | No | Required | Analytics; Fraud prevention, security and compliance; Advertising or marketing |
| **Device or other IDs** → Advertising ID, app set ID (and IDs related to signed-in accounts, where applicable) | Yes | Yes | No | Required | Advertising or marketing; Analytics; Fraud prevention, security and compliance |

Notes:
- "Required" is the conservative answer: outside consent regions users cannot switch this SDK
  collection off inside the App once banners are active (after the first session). The
  rewarded ad is optional, but the banner is not. In EEA/UK/CH no ad is requested until the
  UMP step has completed; in US states with a published US-states message, users can opt out
  of sale/sharing via Settings → Privacy options, but basic ad serving data is still collected.
- Google lists the purposes for the SDK as a whole, so every purpose is declared for every
  type. Approximate location is declared although the App requests no location permission.
- "Shared" is answered **Yes** for all types, consistent with the privacy policy's US-state
  section, which does not claim that no sale/sharing takes place.

## Not collected or shared

| Category | Why not |
|---|---|
| **Financial info** (purchase history, payment info, other financial info) | **Not collected** (GR-10). Rates, amounts asked and "Paid ✓" labels are typed by the user and stay on the phone; the pre-build ruling says locally recorded amounts are not "Financial info" because nothing is collected. No purchases, no payment features, no bank/UPI linking. |
| **Personal info** (name, email, user IDs, address, phone number, other) | **Not collected** (GR-10). The optional household name and vendor labels (which may be people's names) stay on the phone and appear only on cards the user chooses to share. No account. Signed-in-account identifiers the SDK may read are covered by "Device or other IDs" (compliance-gate to confirm the mapping, as for the other apps). |
| **Contacts** | **Not accessed** (GR-10). The user picks the recipient inside the app chosen from the share sheet. |
| App activity → Other user-generated content | Not collected. The register, notes and cards stay on the phone; they leave only through the user's Share tap or the user's own Auto Backup. |
| Files and docs | Not collected. The Hisaab card and year PDF are made by the App and handed to the share sheet at the user's request, then deleted from cache. |
| Precise location, Photos and videos, Audio, Health and fitness, Messages, Calendar, Web browsing | Not accessed. No such permissions; no web content (the policy link opens the external browser). |
| App activity → In-app search history, Installed apps, Other actions | Not collected. |

## Local-only data (never leaves the device through our code)

| Data | Where | Removed by |
|---|---|---|
| Vendors (label, shape, usual quantity, unit, free leaves, no-deduction switch, short note, start date, order) | SQLite `ghar_register.db` | Delete vendor; Delete everything; clear storage; uninstall |
| Daily marks (changed quantity, didn't come, leave) and rate changes | SQLite | Delete a month; delete vendor; Delete everything; clear storage; uninstall |
| Settled months (register total, amount the vendor asked, "Paid ✓" label) | SQLite | Delete a month; delete vendor; Delete everything; clear storage; uninstall |
| Settings: language, Hindi numerals, reminder on/off and time, household name, setup done | SQLite settings | Settings; Delete everything; clear storage; uninstall |
| Hisaab card PNG / year PDF | App cache, deleted right after the share sheet returns | Automatic |
| Session count (no ads in the first session) | `studio.session_count` (studio_core, shared_preferences) | Clear storage; uninstall |
| UMP consent state | Stored on device by the UMP SDK | Settings → Privacy options (where shown); clear storage; uninstall |

**Android Auto Backup:** `android:allowBackup` is not set, so Auto Backup is on by default and
the data above (not the cache) can be included in the user's own Google backup and restored to
a new device. Accepted by GR-8 and disclosed in both policies. Because of it, the listing and
the app never claim "your data never leaves your phone"; they say "No account, no login. We
never receive your register."

## Must stay consistent with
- `store/privacy-policy.md` and `store/privacy-policy.hi.md`: the same five SDK data groups,
  no developer collection, local register including names of people the user pays, user-
  initiated card and PDF sharing, Auto Backup, deletion (vendor, month, all), reminder off by
  default, the banner placement, the rewarded year-PDF offer and "no ads in the first session",
  US-state sale/share wording.
- The 11-permission release manifest above, re-confirmed on the signed AAB.
- `store/listing.md`: the GR-8 privacy sentence and no Finance wording (GR-2).

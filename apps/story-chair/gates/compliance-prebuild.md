---
gate: compliance-prebuild
app: story-chair
verdict: PASS
reviewer: compliance-gate
date: 2026-12-05
attempt: 1
---

# Compliance pre-build review: Story Chair (new data category, CLAUDE.md rule 4)

## Verdict
**PASS (pre-build, conditional)**: Story Chair may go to spec and build **only under binding conditions SC-0 to SC-14 below**. Recording the user's voice for a core, user-started, foreground-only feature is allowed by Play policy. Recordings that stay on the device and leave it only through a share-sheet action the user starts are neither "collected" nor "shared" under the Data safety rules. Two things are new for this studio: the microphone permission and a new local data type (voice recordings). Both depart from checklist items B11 and B12, so the Orchestrator must log the exception first (SC-0).

This is not a ship verdict. The full 60-item `gates/compliance.md` review against the built app and the release AAB is still required. Breaking any condition below is an automatic BLOCK at that gate.

## Scope reviewed
- `apps/story-chair/concept.md` (2026-12-05) and `handoffs/01-market-analyst-to-uniqueness-auditor.md`.
- `packages/studio_core/lib/src/bootstrap.dart`: consent runs before ads initialise. `studio_core` depends on `google_mobile_ads` ^9.2.0.
- Precedent: `apps/yarn-runway/store/data-safety.md` (AdMob rows) and the Auto Backup rulings in `apps/*/gates/compliance.md`.
- No `app/`, `spec.md` or `store/` exists yet. Nothing was built or inspected at code level.

## Policy checks (2026-12-05)
- Play Policy Center index (play.google.com/about/developer-content-policy/): **not fetchable** (robots.txt unreachable), the same as on 2026-12-02. Help Center sources were checked instead on 2026-12-05:
  - **Data safety guidance** (support.google.com/googleplay/android-developer/answer/10787469):
    - Data "only processed locally on the user's device and not sent off device" does not need to be disclosed.
    - "Audio files → Voice or sound recordings" is a data type.
    - Transfers made "based on a specific user-initiated action, where the user reasonably expects the data to be shared" are exempt from "sharing".
    - An on-device transfer to another app must be disclosed **unless** an exemption applies.
    - Apps that collect no data must still provide a privacy policy.
  - **User Data policy** (answer/10144311):
    - The microphone counts as personal and sensitive user data.
    - Prominent disclosure and consent are required when data use is not within the user's reasonable expectation.
    - The disclosure must be in the app, shown in normal use, describe the data and its use, and get affirmative consent. It cannot be auto-dismissed.
    - All apps must post a privacy policy.
  - **Permissions and APIs that Access Sensitive Information** (answer/16558241):
    - Request dangerous permissions at runtime, in context, with a clear explanation.
    - Offer a reasonable alternative if the user declines.
    - No microphone-specific restriction applies outside call-audio recording.
- From the reviewer's standing knowledge (not re-fetched today, re-check at the full gate):
  - Android 14+ requires the `microphone` foreground-service type plus a Play FGS declaration for background recording. This app avoids that entirely (SC-3).
  - `USE_EXACT_ALARM` is restricted to alarm and calendar apps. This app must not use it (SC-9).

## Ruling on the new data category
| Data | Where it lives | Collected (Data safety)? | Shared? | Reason |
|---|---|---|---|---|
| Voice recordings (AAC) | App-private storage only | **No** | **No** | Our app never transmits them. Each Send is a specific user tap through the system chooser, and the user picks the recipient and expects the data to go there (user-initiated exemption). |
| Story card image (question, date, optional first name) | App-private / cache | No | No | Same reason as recordings |
| Family-typed custom questions, storyteller first name, reminder time | Local preferences/DB | No | No | Never sent off the device by our code. Never logged to analytics. |
| Question text read aloud | Passed to the device's system TTS engine | No | No | Processed on the device by a system service at the user's request |

Mic access is within reasonable user expectation: it is the core feature, it starts on an explicit tap, and there is no background use. So the User Data policy's *mandatory* prominent disclosure is not triggered. The studio still requires a disclosure-grade rationale screen (SC-2) because the audience is senior and any doubt goes against us.

## Binding conditions
**SC-0. Orchestrator exception record (before spec).** Checklist B11 (permission allow-list) and B12 (microphone forbidden) are departed from for this app only. The Orchestrator logs a one-line decision in `studio/decisions/log.md` under matrix row 13 ("new data category"). The line must name `RECORD_AUDIO`, `POST_NOTIFICATIONS` and, if used, `RECEIVE_BOOT_COMPLETED`, and cite this file. Without that line this PASS is void.

**SC-1. Permission allow-list.** The merged release manifest may contain only:
- the standard AdMob/UMP set already verified on our other apps (the 9 permissions);
- `RECORD_AUDIO`;
- `POST_NOTIFICATIONS`;
- `RECEIVE_BOOT_COMPLETED`, only to restore the daily reminder after reboot.

Explicitly forbidden: `FOREGROUND_SERVICE` / `FOREGROUND_SERVICE_MICROPHONE`, `WAKE_LOCK` declared by our code, `READ_MEDIA_AUDIO`, `READ/WRITE_EXTERNAL_STORAGE`, `MANAGE_EXTERNAL_STORAGE`, `MODIFY_AUDIO_SETTINGS` unless a plugin requires it and compliance approves it, `BLUETOOTH*`, `READ_PHONE_STATE`, contacts, camera, location, `SCHEDULE_EXACT_ALARM`, `USE_EXACT_ALARM`, `SYSTEM_ALERT_WINDOW`. platform-core/builder must vet each plugin's merged manifest (recorder, share, zip, notifications, TTS) before adding it. Any plugin that merges an extra permission needs `tools:node="remove"` plus compliance sign-off, or must be replaced.

**SC-2. Rationale screen before the system prompt (Hindi and English).**
- Show it in context, on the first tap of "Bolo / Speak". Never at launch or during onboarding before the user has tried to record.
- Full screen, large text, two buttons: "Continue" (which then calls the system dialog) and "Not now". No auto-dismiss and no timer. Tapping back counts as "Not now".
- Required wording, or equivalent, approved at the full gate: "Story Chair uses the microphone only while you are recording an answer. Your recordings are saved on this phone. Nothing is sent anywhere unless you tap Send."
- No ad on this screen, on the permission-denied screen, or on the recording screen.

**SC-3. Mic use limits.**
- The recorder runs only between the Start tap and the Stop tap, with the app in the foreground.
- On `AppLifecycleState.inactive`/`hidden`/`paused`, on audio-focus loss (for example an incoming call), or on screen-off, the recording stops and saves automatically and tells the user so.
- No foreground service and no background recording of any kind.
- Keep the screen on during recording with the window keep-screen-on flag (no `WAKE_LOCK`).
- Hard cap of 15 minutes per clip with auto-stop and save. A countdown may appear only in the final 60 seconds, which avoids rushing users per the concept.
- A persistent, large "Recording" state (colour plus text, not colour alone) is shown while the mic is open.
- No speech recognition, `SpeechRecognizer`, transcription, voice analysis, wake word, or audio sent to any SDK or endpoint. Audio bytes are never passed to analytics or ads.

**SC-4. Denied permission path.** If the user declines, the app stays usable: they can read questions, replay and re-share existing stories, and change settings. Show one calm explanation with an "Open settings" button. Never loop re-prompts, and respect "don't ask again". There is no paywall or nag.

**SC-5. Storage.**
- Recordings, card images and exports live only in app-private storage (`getApplicationDocumentsDirectory` / cache). No MediaStore writes and no shared storage.
- Sharing goes through a `FileProvider` content URI with a temporary read grant (for example `share_plus`).
- "Send all as a folder" builds the zip in cache, shares it via the chooser or saves it via SAF `ACTION_CREATE_DOCUMENT` (no permission), then deletes the temporary zip.

**SC-6. Send is always user-initiated.** Every transfer needs a fresh user tap that opens the system share sheet (or SAF). Not allowed:
- default recipient, auto-send or scheduled send;
- "send to family automatically";
- direct intents to a specific messenger package;
- background upload.

Adding any of these voids the Data safety ruling above. It would make recordings "shared" or "collected" and needs a new compliance review.

**SC-7. Backup exclusion.**
- The recordings directory, story card images and export cache are **excluded from cloud backup**. Use `android:dataExtractionRules` (API 31+, `<cloud-backup>` excludes) and `android:fullBackupContent` (API ≤ 30) excludes.
- Device-to-device transfer may include recordings (`<device-transfer>`): this is a user-initiated phone-to-phone move.
- Settings and question-deck state may back up.

Reasons:
- (a) The "nothing leaves the phone unless you tap Send" claim would be false with Auto Backup to Google Drive.
- (b) Voice is sensitive.
- (c) Android's 25 MB Auto Backup quota would be exceeded by audio, which silently stops *all* backup for the app.

The app must say plainly, in Settings and in an empty-state hint on My Stories: "Stories are kept only on this phone. Use Send all to keep a copy with your family."

**SC-8. Deletion.**
- Delete one story, with confirmation.
- "Delete all my recordings" in Settings, with confirmation.
- The privacy policy states that uninstalling deletes everything that was not sent.

**SC-9. Notifications.**
- Ask for `POST_NOTIFICATIONS` (Android 13+) only when someone sets a reminder time, after an in-context explanation.
- Use daily inexact scheduling only (for example `AndroidScheduleMode.inexactAllowWhileIdle`). No exact alarms.
- Notification text is the generic "Today's question is waiting". Never story content, never an ad, never urgency or guilt copy.
- An off switch sits in Settings.

**SC-10. Ads (senior audience, extra care).**
- Anchored banner on the **My Stories shelf only**, and never in the first session (studio rule).
- At least 32 dp clear space between the banner and any play/share/delete control. The banner must never be adjacent to Send.
- No interstitial, app-open or rewarded ads, and none on Home, Record, rationale, denied, Settings or onboarding screens.
- `RequestConfiguration` max ad content rating **G**.
- The Google Mobile Ads SDK and UMP are the **only** third-party SDKs allowed. Once `RECORD_AUDIO` is granted, every in-process SDK inherits it, so adding any other SDK needs a new compliance review.
- Start-up goes through `StudioBootstrap`. Ads are called only via `AdsService`.

**SC-11. Data safety (to be drafted at listing).**
- Use the same AdMob rows as `apps/yarn-runway/store/data-safety.md`, re-verified against the SDK version at build time.
- "Audio → Voice or sound recordings": **not collected, not shared**, with this justification recorded: processed and stored on device only; transfers happen only through a specific user-initiated share action to a recipient the user chooses.
- Personal info (name): not collected (the first name stays local).
- Permission bullet lists `RECORD_AUDIO`, `POST_NOTIFICATIONS` and `RECEIVE_BOOT_COMPLETED`, each with its purpose.

**SC-12. Privacy policy wording (from `templates/privacy-policy.md`).** The policy must add:
- a "Microphone and recordings" section: what is recorded, when, where it is stored, that we never receive it, that Send hands the file to the app the user picks (whose own policy then applies), the cloud-backup exclusion and device transfer, and deletion;
- the system TTS engine reading question text;
- the AdMob section, as in our other apps.

The policy must be published in English and Hindi.

**SC-13. Listing and in-app copy.** Must not include:
- "dementia", "Alzheimer", "memory loss", "memory care", "cognitive", "brain", "therapy" or "reminiscence therapy", or any health or wellbeing benefit claim;
- "AI";
- "secure" or "encrypted" (files are not encrypted);
- any messenger brand name, including "WhatsApp", in title, short or full description, or screenshots text (F53). Use "your messaging apps".

Must include:
- the privacy claim in exactly checkable form: "Recordings stay on your phone until you choose to send them."

**SC-14. Audience.**
- Declared target audience 16–17 and 18+, not in Families.
- Question decks, art and copy address the older adult storyteller. No prompts written to children and no child-styled art.
- Questions keep the concept's exclusions: no illness, death or money prompts. Family-typed custom questions are the user's own.

## Defects
None at concept stage. A breach of SC-0 to SC-14 found at the full gate is a BLOCK.

## Notes
- `scripts/validate_repo.py` `GATE_FILES` does not include `compliance-prebuild`. Before any commit, platform-core must add it, otherwise validation fails with "unexpected gate file name". This file was written at that name as instructed.
- Residual risk accepted: Play reviewers sometimes ask for a video of mic use. Prepare a short screen capture of rationale → record → stop → share for the App content/permissions questions.

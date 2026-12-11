---
gate: compliance-prebuild
app: ghar-register
verdict: PASS
reviewer: compliance-gate
date: 2026-12-05
attempt: 1
---

# Compliance pre-build review: Ghar Register (household vendor register, India)

## Verdict
**PASS (pre-build, conditional)**: Ghar Register may go to spec and build under binding conditions GR-1 to GR-10. It collects no new data category off the device. Vendor names, quantities, rates, amounts and attendance stay local, and the bill card leaves only through a share action the user starts.

The main policy risks are:
- drifting into Financial Services or payments;
- banner and interstitial placement in a dense tap list;
- domestic workers' third-party data creeping beyond a name.

This is not a ship verdict. The full `gates/compliance.md` review on the release AAB is still required.

## Scope reviewed
- `apps/ghar-register/concept.md` (2026-12-05) and `handoffs/01-market-analyst-to-uniqueness-auditor.md`.
- `packages/studio_core/lib/src/bootstrap.dart` (consent before ads init).
- AdMob precedent: `apps/yarn-runway/store/data-safety.md`.
- No `app/`, `spec.md` or `store/` exists yet.

## Policy checks (2026-12-05)
- Play Policy Center index: not fetchable (robots.txt unreachable). Help Center Data safety (answer/10787469) and User Data (answer/10144311) were checked:
  - local-only data is not disclosed;
  - a user-initiated share to a recipient the user expects is exempt from "sharing";
  - all apps need a privacy policy.
- From the reviewer's standing knowledge (re-check at the full gate): Play Console requires every app to complete the **Financial features** declaration, and the Financial Services policy applies to apps offering financial products or services. A household record of amounts owed is neither, provided GR-2 holds.

## Ruling on data
| Data | Whose | Collected / shared |
|---|---|---|
| Vendor/help names and roles, daily quantities, attendance and leave, rates, monthly totals, "Paid ✓" mark, vendor's asked amount | User and third parties (vendors, domestic help), typed by the user | Local only: not collected, not shared |
| Household name on the Hisaab card (optional) | User | Local; the card image leaves only via the share sheet (user-initiated exemption) |
| AdMob SDK data | User | Collected and shared by the SDK: standard rows, as in our other apps |

Amounts recorded locally are **not** "Financial info" in Data safety, because nothing is collected.

## Binding conditions
**GR-1. Permissions.**
- Allowed: the verified AdMob/UMP set (9 permissions), plus `POST_NOTIFICATIONS`, plus `RECEIVE_BOOT_COMPLETED` (only to restore the reminder).
- Not allowed:
  - contacts, SMS (no bill or UPI SMS parsing), call log, phone state, camera, location, storage or media permissions;
  - `SCHEDULE_EXACT_ALARM` / `USE_EXACT_ALARM`, `QUERY_ALL_PACKAGES`.
- The Orchestrator logs the `POST_NOTIFICATIONS` + `RECEIVE_BOOT_COMPLETED` addition (checklist B11 allow-list) in `studio/decisions/log.md` under matrix row 13 before build.

**GR-2. Stay out of Finance.**
- No UPI or payment deep links, no payment initiation, no bank/wallet linking, no QR pay.
- No lending, credit, "udhaar"-for-sale, interest, EMI or loan calculators.
- No salary or payroll compliance claims (minimum wage, PF/ESI).
- "Paid ✓" is a user's label only.
- Listing and copy avoid "payment app", "UPI", "wallet", "khata" in the merchant-credit sense, "finance" and "salary management".
- Category House & Home. Financial features declaration: "My app doesn't provide any financial features".

**GR-3. Field minimisation for vendors and domestic help.**
- Allowed: name or label, service type, usual quantity or presence, rate, leave allowance, notes (short free text).
- **Not allowed in v1:** phone number, address, photo, Aadhaar or any ID document number, police-verification details, bank/UPI ID, age or date of birth.
- Helper text must not invite sensitive notes.
- Sharing to a vendor happens through the share sheet. The user picks the contact inside the messenger, so no contacts permission is needed.

**GR-4. Ads placement.**
- Anchored adaptive banner outside the scroll area on the Aaj screen and the vendor list only. List bottom padding must keep every −/+/"nahi aaya"/"chhutti" control at least 24 dp from the banner.
- No banner on:
  - the Hisaab check screen (numeric entry, so no ads while typing);
  - the card preview or the range-marking dialog;
  - the first screen of the first session (studio rule).
- `RequestConfiguration` max ad content rating **G**.
- Start-up goes through `StudioBootstrap`. Ads are called only via `AdsService`.

**GR-5. Interstitial rules.**
- **Never triggered by returning from the share sheet.** That is an app-resume moment and the user did not expect it.
- At most, show one after the user taps an in-app "Done" on the month-settled screen.
- Never in the first session or the first 7 days, at most once per day, and at least 90 s since any full-screen ad (`InterstitialPacer`).
- It may be dropped entirely. Compliance prefers that.

**GR-6. Rewarded "year PDF".**
- Opt-in, with a clear label ("Watch an ad to make the year PDF").
- Always grants the reward.
- The PDF and the Hisaab card never contain ads or ad-like elements.
- A failed ad load offers a retry, not a dead end.

**GR-7. Card and export files.**
- Rendered into cache and shared via a `FileProvider` URI through the system chooser (or saved via SAF), then cleaned up.
- No MediaStore writes, no storage permission.
- No direct intent to a specific messenger package.

**GR-8. Backup.**
- Auto Backup (`allowBackup` unset) is **accepted**, as for our other apps. The data is small, belongs to the user, goes to their own Google backup, and loss on a cheap phone would hurt the user more than the backup risks.
- It must be disclosed in the privacy policy.
- Because of the backup, listing and in-app copy must **not** claim "your data never leaves your phone". Use "No account, no login. We never receive your register."

**GR-9. Notifications.**
- Ask for `POST_NOTIFICATIONS` only when the user turns on a reminder, after an in-context Hindi/English explanation.
- Daily inexact schedule only.
- Text is generic ("Aaj ka register") and never shows amounts or names on the lock screen.
- No ads in notifications. An off switch sits in Settings.

**GR-10. Privacy policy and Data safety.**
- The policy (English and Hindi) covers:
  - local-only register data, including names of the people the user pays;
  - user-initiated card sharing;
  - Auto Backup;
  - deletion (vendor, month, all);
  - the standard AdMob section.
- Data safety uses the standard AdMob rows (re-verified for the SDK version at build). Financial info, Personal info and Contacts are not collected.
- Target audience 18+ (adult heads of household), not in Families.

## Defects
None at concept stage.

## Notes
- The Hindi strings, including the privacy policy and permission rationale, need a fluent review before listing (handoff risk). Compliance will check that the Hindi and English say the same thing.
- `scripts/validate_repo.py` `GATE_FILES` does not include `compliance-prebuild`. platform-core must add it before commit.

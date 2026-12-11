# Privacy Policy for Flyaway Ticket

_Last updated: 2026-12-11_

> **Draft status (remove this box before publishing):**
> - **No public URL exists yet.** Play requires this policy at a public URL. Hosting is a
>   Founder item (F-13; docs/tools-and-accounts.md #5). The release build must pass the real
>   URL with `--dart-define=PRIVACY_POLICY_URL=...`; the app's default is a placeholder.
> - `{{Developer name}}` and `{{SUPPORT_EMAIL}}` are placeholders (F-12).
> - **The section "US state privacy rights (including California)" is word for word the
>   section the Founder approved for Float Rule on 2026-12-02** (studio/decisions/
>   2026-12-02-founder-checklist-first-release.md, H2-2; copied from Boiler Shift's policy,
>   which was checked against it with a diff). It was drafted by an AI agent and is not legal
>   advice. Its opt-out description is accurate only if the AdMob account publishes a **US
>   states regulations message** in AdMob → Privacy & messaging, so that Google's consent tool
>   shows a "Privacy options" entry to US users (Founder item H2-3, still open). If that
>   message is not set up, that paragraph must be rewritten before release.
> - The compliance-gate checks this text against `store/data-safety.md` and the merged
>   release manifest.

This policy describes how Flyaway Ticket (the "App"), published by {{Developer name}} ("we",
"us"), handles information. The App is a free pixel chase game that shows ads. You play a
record-shop clerk chasing a concert ticket that the wind has blown away.

## Summary
- We have no servers and no accounts, and our own code sends nothing off your phone.
- Your progress and settings are saved on your phone only (and in your own Android backup,
  if you have backup turned on).
- The ads in the App come from Google AdMob. Google's ad software collects device
  identifiers, approximate location, app interactions and diagnostics. You have choices about
  how Google uses this, described below.

## What the App keeps on your phone
The App saves, in its private storage on your device:
- your progress: the stars, best score and best catch time for each chase, and your best
  Daily Wind time for the current day, saved together with that day's date;
- your settings: music, sound effects, vibration and reduced particles on or off;
- a count of how many times the App has been opened (used to keep banners and interstitial ads
  out of your first session);
- the privacy choice you make in Google's consent form, stored by Google's consent tool.

A chase you are playing is kept in memory only; its result is saved when the chase ends. The
Daily Wind uses your phone's date to choose the day's wind; apart from the Daily Wind best
above, the date is not stored, and it is never sent. We never receive any of this. **Settings → Reset progress** deletes your stars, best scores, best
times and Daily Wind bests. Clearing the App's storage in Android settings, or uninstalling the
App, removes all of it from the phone.

**Android backup.** The App does not opt out of Android's standard app-data backup. If backup
is turned on for your Google account, Android may copy the data listed above into your
device backup in your Google account and restore it when you set up a new phone. That backup
is managed by you and Google under your Google account settings. We cannot see or access it.
You can turn backup off in your phone's settings.

## What we collect
Nothing. We do not ask for your name, email address, contacts, photos, files or location,
the App has no sign-in, and you cannot type or upload any content. The App does not request
any location, camera, microphone, contacts, storage or notification permission. It plays
only its own built-in music and sounds and records nothing. The chases are built into the App;
nothing is fetched from the internet to play.

## Advertising (Google AdMob)
The App shows ads served by Google through the Google Mobile Ads SDK. No banner and no
interstitial ad is shown in your first session (an optional rewarded ad you choose may be).
After that:
- a banner may appear on the title screen, the district map and the results card, never
  while you are playing a chase;
- a full-screen ad may appear when you leave the results card, after every third finished
  chase and at most once every 3 minutes.

At any time you may choose to watch a rewarded ad for one of two optional extras: a **Second
Wind** after the ticket reaches the river (the chase goes back 3 seconds, once per attempt),
or the **Slow-mo ghost**, a half-speed replay with every warning labelled (the normal replay
is free). Before any such ad loads, the App shows what you would get, with **Watch ad** and
**Not now**; an ad plays only if you choose Watch ad. If no ad is available, nothing is used.
Settings shows no ad. The App has no in-app purchases and no virtual currency.

To serve and measure ads and to prevent fraud, Google's SDK collects the following from your
device and sends it to Google, as Google describes in its own disclosure for the SDK:
- **Device or other identifiers:** the Android advertising ID and app set ID, and, where
  applicable, other identifiers related to accounts signed in on the device;
- **Approximate location:** estimated from your IP address (the App itself does not access
  your location);
- **App interactions:** such as app launches, taps and ad views;
- **Diagnostics:** such as crash logs, launch time, hang rate and energy use.

Google encrypts this data in transit. How Google uses it is explained at
https://policies.google.com/technologies/partner-sites and in Google's Privacy Policy at
https://policies.google.com/privacy. Ads are requested with a maximum content rating of PG.
You can reset or delete your advertising ID in your phone's settings (for example Settings →
Privacy → Ads, or Settings → Google → Ads, depending on your phone).

## Consent in the EEA, UK and Switzerland
In these regions, the App shows Google's consent form (Google User Messaging Platform) before
any ad is requested. Ads load only after that step is complete. Your choices decide whether
Google may store information on your device and use your data for personalised ads. If you
decline personalisation, Google may still show ads that are not personalised or "limited
ads", in line with your choices. You can change your decision at any time in **Settings →
Privacy options**.

## US state privacy rights (including California)
_[HUMAN REVIEW REQUIRED: see the box at the top.]_

Several US state laws, including the California Consumer Privacy Act as amended by the
California Privacy Rights Act (CCPA/CPRA), give residents rights over personal information
and define "selling", "sharing" and "targeted advertising" broadly.

- **We do not claim that no "sale" or "sharing" happens.** We do not collect your
  information ourselves and we do not sell it for money. However, the App lets Google's ad
  SDK collect the identifiers, approximate location, app interactions and diagnostics listed
  above so that Google can show ads, which may be personalised. Under these laws, making that
  information available to Google for personalised (cross-context behavioural) advertising
  may count as "sharing", "selling" or processing for "targeted advertising". In the 12 months
  before the date above, the categories involved are: identifiers; internet or other
  electronic network activity (app interactions); approximate geolocation; and diagnostic
  information. The recipient is Google, as our advertising partner.
- **How to opt out.** If you are in a US state with these laws, the App shows a
  **Settings → Privacy options** entry, provided by Google's consent tool. Use it to opt out
  of the sale or sharing of your personal information and of targeted advertising. Google then
  limits how it uses data from the App (Google calls this restricted data processing), and you
  may still see ads that are not personalised. You can also reset or delete your advertising
  ID in your phone's settings, as described above.
- **Sensitive personal information.** The App does not collect or use sensitive personal
  information.
- **Your other rights.** You may have the right to know what personal information is
  collected, to access, correct or delete it, and not to be treated differently for using
  your rights. We hold no personal information about you, so there is nothing on our side to
  provide or delete. Data held by Google can be managed with Google's tools (see "Your
  choices and requests"). You, or an agent you authorise, can contact us at the address
  below and we will help.
- **Retention.** We keep nothing. Google keeps advertising data according to its own
  policies linked above.

## Children
The App is intended for people aged 16 and over. It is not directed to children under 13,
and we do not knowingly collect information from children. The App does not ask for your
age.

## Your choices and requests
Depending on where you live (for example under the GDPR, the UK GDPR or US state laws), you
may have rights to access, correct, delete or object to the use of personal data.
- **On your phone:** use Settings → Reset progress, clear the App's storage, or uninstall it.
- **With Google:** change your privacy choices in **Settings → Privacy options** where shown,
  reset or delete your advertising ID, or use https://myaccount.google.com/data-and-privacy.
- **With us:** write to the address below. We will answer, even though we hold no data
  about you.

## Changes to this policy
If this policy changes, we will publish the new version at this address and update the date
at the top.

## Contact
{{SUPPORT_EMAIL}}

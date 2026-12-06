# Privacy Policy for Needle Hour

_Last updated: 2026-12-05_

> **Draft status (remove this box before publishing):**
> - **No public URL exists yet.** Play requires this policy at a public URL. Hosting is a
>   Founder account item (docs/tools-and-accounts.md #5). The release build must pass the real
>   URL with `--dart-define=PRIVACY_POLICY_URL=...`; the app's default is a placeholder.
> - `{{Developer name}}` and `{{SUPPORT_EMAIL}}` are placeholders (account items #1 and #7).
> - **HUMAN REVIEW REQUIRED (Founder or counsel): the section "US state privacy rights
>   (including California)".** It was drafted by an AI agent and is not legal advice. Its
>   opt-out description is accurate only if the AdMob account publishes a **US states
>   regulations message** in AdMob → Privacy & messaging, so that Google's consent tool shows
>   a "Privacy options" entry to US users. If that message is not set up, that paragraph
>   must be rewritten before release.
> - The compliance-gate checks this text against `store/data-safety.md` and the merged
>   release manifest (notification, start-at-boot and vibration permissions).

This policy describes how Needle Hour (the "App"), published by {{Developer name}} ("we",
"us"), handles information. The App is a free tool for people who build and use pinhole
cameras, and it shows ads. It works out hole sizes and coverage for a camera you design,
turns a light reading into an exposure time, runs a countdown for each frame and keeps a log
of very long (solargraphy) exposures, with optional reminders.

## Summary
- We have no servers and no accounts, and our own code sends nothing off your phone.
- Everything you enter (cameras, films, frames and notes, solargraphy cards) is stored only on
  your phone (and in your own Android backup, if you have backup turned on).
- Reminders are local notifications created on your phone. No reminder passes through us or
  any server.
- The ads in the App come from Google AdMob. Google's ad software collects device
  identifiers, approximate location, app interactions and diagnostics. You have choices about
  how Google uses this, described below.

## What the App keeps on your phone
The App saves, in its private storage on your device:
- **your cameras:** name, focal length, format and image size, hole constant, design or
  measured mode, measured hole diameter and material thickness;
- **your films:** the name you type, ISO and reciprocity values (none, a power-law exponent or
  a table of points);
- **your countdown frames:** camera and film name, exposure time, your note, the planned end
  time of a running frame and whether it finished;
- **your solargraphy cards:** label, start date, the place text you type, planned end date,
  whether a reminder is on, and your note;
- **scheduled reminders:** when you switch a reminder on, Android's notification system and
  the App's notification component keep the reminder (its time, the title "Time to take down"
  followed by your card label, and a fixed message) so that it can be shown on the end date
  and restored after the phone restarts;
- a count of how many times the App has been opened (used to keep ads out of your first
  session);
- the privacy choice you make in Google's consent form, stored by Google's consent tool.

The App keeps these in one data file in its private folder, plus the small stores of the
notification component and the consent tool. Names, places and notes are free text. Please do
not type personal information into them; they stay on your phone either way. Place is typed
text only: the App never reads your location.

Other apps cannot read the App's private storage, and we never receive any of it. You can
delete a camera, film, frame or card in the App; switching a reminder off or deleting its card
cancels the reminder. Clearing the App's storage in Android settings, or uninstalling the App,
removes all of it from the phone.

**Android backup.** The App does not opt out of Android's standard app-data backup. If backup
is turned on for your Google account, Android may copy the data listed above into your device
backup in your Google account and restore it when you set up a new phone. That backup is
managed by you and Google under your Google account settings. We cannot see or access it. You
can turn backup off in your phone's settings.

## Permissions
- **Notifications** (`POST_NOTIFICATIONS`): on Android 13 and later, the App asks for this
  once, when you first switch on a solargraphy reminder. It is used only to show those
  reminders, one at about 09:00 on a card's planned end date. If you decline, everything else
  works; you can change it later in Android settings.
- **Run at startup** (`RECEIVE_BOOT_COMPLETED`): lets the App's notification component put your
  scheduled reminders back after the phone restarts or the App is updated. It reads nothing
  else.
- **Vibration** (`VIBRATE`): short vibrations during a countdown, 10 seconds before the end of
  exposures of 30 seconds or more and when a frame ends.
- While a frame is running, the App keeps the screen on with a standard window setting; this
  needs no permission.
- Internet and network-state access, and the advertising-ID permissions, are added by Google's
  ad software and are used for ads only (see below).

The App does not request location, camera, microphone, contacts, storage, calendar or exact
alarm permissions.

## What we collect
Nothing. We do not ask for your name, email address, contacts, photos, files or location,
and the App has no sign-in.

## Advertising (Google AdMob)
The App shows ads served by Google through the Google Mobile Ads SDK. No ad of any kind is
shown in your first session. After that:
- a banner may appear at the end of the Cameras list, below the result on the Designer screen
  and at the end of the Films list;
- a full-screen ad may appear when you leave the Countdown screen after a frame has finished
  (at most once every 90 seconds, and never while a frame is still running).

The Exposure, Countdown, Solargraphy, editor and Settings screens show no banner. The App has
no rewarded ads and no in-app purchases. The App does not pass anything you enter (cameras,
films, frames, cards, notes) to the ads SDK.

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
- **On your phone:** delete cameras, films, frames or cards in the App, switch reminders off,
  turn off the App's notifications in Android settings, clear the App's storage, or uninstall
  it.
- **With Google:** change your privacy choices in **Settings → Privacy options** where shown,
  reset or delete your advertising ID, or use https://myaccount.google.com/data-and-privacy.
- **With us:** write to the address below. We will answer, even though we hold no data
  about you.

## Changes to this policy
If this policy changes, we will publish the new version at this address and update the date
at the top.

## Contact
{{SUPPORT_EMAIL}}

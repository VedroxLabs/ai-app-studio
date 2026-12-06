# Privacy Policy for Baithak Voice

_Last updated: 2026-12-06_

> **Draft status (remove this box before publishing):**
> - **No public URL exists yet.** Play requires this policy at a public URL. Hosting is a
>   Founder account item (docs/tools-and-accounts.md #5). The release build must pass the real
>   URL with `--dart-define=PRIVACY_POLICY_URL=...`; the app's default is a placeholder.
> - The policy is published in **English and Hindi** (`privacy-policy.hi.md`, compliance SC-12).
>   The English text governs if the two differ. The Hindi text needs a fluent review.
> - `{{Developer name}}` and `{{SUPPORT_EMAIL}}` are placeholders (account items #1 and #7).
> - **HUMAN REVIEW REQUIRED (Founder or counsel): the section "US state privacy rights
>   (including California)".** It was drafted by an AI agent and is not legal advice. It is
>   word for word the float-rule section approved on 2026-12-02 (checked with a diff). Its
>   opt-out description is accurate only if the AdMob account publishes a **US states
>   regulations message** in AdMob → Privacy & messaging, so that Google's consent tool shows
>   a "Privacy options" entry to US users. If that message is not set up, that paragraph
>   must be rewritten before release.
> - The compliance-gate checks this text against `store/data-safety.md` and the merged
>   release manifest.

This policy describes how Baithak Voice (the "App"), published by {{Developer name}} ("we",
"us"), handles information. The App asks one question a day, in Hindi or English. You answer
by speaking, and you can send your recording to your family with your phone's share menu. The
App is free and shows ads.

## Summary
- We have no servers and no accounts, and our own code sends nothing off your phone.
- **Recordings stay on your phone until you choose to send them.** When you tap Send, your
  phone's share menu opens and you choose the app and the person. We never receive your
  recordings.
- Your settings and questions are saved on your phone. Recordings and picture cards are not
  copied to cloud backup.
- The ads in the App come from Google AdMob. Google's ad software collects device
  identifiers, approximate location, app interactions and diagnostics. You have choices about
  how Google uses this, described below.

## Microphone and recordings
- **What is recorded, and when.** The App uses your phone's microphone only while you are
  recording an answer: from the moment you tap **Speak** until you tap **Stop**. Before the
  App asks for microphone permission the first time, it explains why. The App never records
  in the background. If you leave the App, a call comes in, another app takes the sound, or
  the screen turns off, the recording stops and is saved, and the App tells you. A single
  recording stops at 15 minutes.
- **Where it is stored.** Each recording is saved as an audio file in the App's private
  storage on your phone, together with a list of which question it answers and when. If you
  keep the picture card switched on, the App also draws a picture card (the question, the date
  and the storyteller's first name, if you entered one) and saves it in the same private
  storage. Other apps cannot read this storage.
- **We never receive it.** The App has no server. It does not turn speech into text, does not
  analyse your voice, and never passes your recordings to the ad software or to anyone else.
- **Sending.** A recording leaves your phone only when you tap **Send** (one answer) or
  **Send all** (all answers in one zip file, made in temporary storage and deleted after
  sharing). Android's share menu then opens, and you choose the app (for example a messaging
  app) and the people to send it to. Nothing is sent automatically. Once you send a
  recording, the app you chose handles it under its own privacy policy, and the people you
  sent it to keep their copy.
- **Backup.** Recordings, picture cards and temporary files are **excluded from cloud
  backup** to your Google account. If you move to a new phone with Android's phone-to-phone
  transfer, that transfer may copy them. To keep a copy safe, use **Send all** to send your
  stories to your family.
- **Deleting.** In **My Stories**, Delete removes one recording from your phone after you
  confirm. **Settings → Delete all my recordings** removes every recording and picture card
  after you confirm. Uninstalling the App deletes everything that you have not sent. Copies you
  already sent stay with the people you sent them to.

## Question read aloud
When you tap **Listen**, or if you switch on reading the question aloud automatically, the
App gives the question text to your phone's text-to-speech service, which reads it out. That
service is part of your phone (it may come from Google or your phone's maker) and works under
its provider's terms. The App sends only the question text to it, never your recordings or
your name.

## What the App keeps on your phone
Besides recordings and picture cards, the App saves in its private storage on your phone:
- your settings: language, whether to read the question aloud, whether to send a picture
  card, and the daily reminder (on or off, and its time);
- the storyteller's first name, if you enter one (shown only on the picture card);
- the question topics you chose and any questions your family typed in;
- which question is today's and which questions were already used;
- a count of how many times the App has been opened (used to keep ads out of your first
  session);
- the privacy choice you make in Google's consent form, stored by Google's consent tool.

We never receive any of this. You can change it in Settings. Clearing the App's storage in
Android settings, or uninstalling the App, removes all of it from the phone.

**Android backup.** The settings and question list above (not recordings or picture cards) may
be copied by Android into your device backup in your Google account if backup is turned on,
and restored when you set up a new phone. That backup is managed by you and Google under your
Google account settings. We cannot see or access it. You can turn backup off in your phone's
settings.

## Daily reminder (notifications)
The reminder is **off** unless you turn it on. When you set a reminder time, the App explains
the reminder and then your phone asks whether notifications are allowed. Once a day, at about
the chosen time, the App shows "Today's question is waiting". The notification never contains
your answers or an ad. To bring the reminder back after the phone restarts, the App re-reads
your reminder setting on the phone. You can turn the reminder off in Settings at any time.

## What we collect
Nothing. We do not ask for your email address, contacts, photos, files or location, and the
App has no sign-in. The App asks for only two permissions: the microphone (to record your
answers) and, if you turn on the reminder, notifications. It does not request location,
camera, contacts, storage or phone permissions.

## Advertising (Google AdMob)
The App shows ads served by Google through the Google Mobile Ads SDK. There are no ads in your
first session. After that, one banner ad may appear at the end of the **My Stories** list. The
App has no full-screen, video or rewarded ads, and no ad appears on the question, recording,
saved, settings or set-up screens. The App has no in-app purchases. Ads are requested with a
maximum content rating suitable for general audiences.

To serve and measure ads and to prevent fraud, Google's SDK collects the following from your
device and sends it to Google, as Google describes in its own disclosure for the SDK:
- **Device or other identifiers:** the Android advertising ID and app set ID, and, where
  applicable, other identifiers related to accounts signed in on the device;
- **Approximate location:** estimated from your IP address (the App itself does not access
  your location);
- **App interactions:** such as app launches, taps and ad views;
- **Diagnostics:** such as crash logs, launch time, hang rate and energy use.

Google encrypts this data in transit. The ad software never receives your recordings, your
picture cards, your name or your questions. How Google uses this data is explained at
https://policies.google.com/technologies/partner-sites and in Google's Privacy Policy at
https://policies.google.com/privacy. You can reset or delete your advertising ID in your
phone's settings (for example Settings → Privacy → Ads, or Settings → Google → Ads, depending
on your phone).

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
The App is intended for adults aged 18 and over. It is not directed to children under 13,
and we do not knowingly collect information from children. The App does not ask for your
age.

## Your choices and requests
Depending on where you live (for example under the GDPR, the UK GDPR, India's Digital Personal
Data Protection Act or US state laws), you may have rights to access, correct, delete or
object to the use of personal data.
- **On your phone:** delete one recording in My Stories, use Settings → Delete all my
  recordings, change or clear the name and questions in Settings, clear the App's storage, or
  uninstall it.
- **With Google:** change your privacy choices in **Settings → Privacy options** where shown,
  reset or delete your advertising ID, or use https://myaccount.google.com/data-and-privacy.
- **With us:** write to the address below. We will answer, even though we hold no data
  about you.

## Changes to this policy
If this policy changes, we will publish the new version at this address and update the date
at the top.

## Contact
{{SUPPORT_EMAIL}}

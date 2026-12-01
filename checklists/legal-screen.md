# Legal screen checklist

Owner: **legal-screen**. Copy into `apps/<slug>/gates/legal.md`.
Policy: **any doubt → don't ship.** This screen is not legal advice. Anything marked
"human review" goes to the Founder or their counsel.

## 1. Name & trademark
- [ ] USPTO Trademark Search: name + key words. Live marks in classes 9/28/41: ____
- [ ] WIPO Global Brand Database: same search. Result: ____
- [ ] EUIPO / TMview: same search. Result: ____
- [ ] Google Play + web search for identical or near-identical app names. Result: ____
- [ ] Name is not a famous brand, celebrity, franchise or character, in any language.
- Verdict for name: clear / **BLOCK** (record searches and dates)

## 2. Assets (art, fonts, audio, content)
- [ ] Every file under `app/assets/` appears in `ASSETS.md`.
- [ ] Each licence permits commercial use in an ad-supported app (Original, CC0, OFL, Apache-2.0,
      MIT, CC-BY with credit shown).
- [ ] No CC-BY-NC, CC-BY-SA, "personal use only", unknown or missing licences.
- [ ] AI-generated assets: tool and terms URL recorded, and terms allow commercial use.
- [ ] Content (quiz facts, text) is original or from CC0/public-domain sources with citation.
      No copyrighted text.

## 3. Dependencies
- [ ] `flutter pub deps` list checked. Every package licence is MIT/BSD/Apache-2.0/Zlib.
- [ ] Any (L)GPL/AGPL/unknown licence: **BLOCK for human review**.
- [ ] Licence notices are reachable in-app (`showLicensePage`).

## 4. Privacy & terms
- [ ] `store/privacy-policy.md` exists, derived from `templates/privacy-policy.md`.
- [ ] Names Google AdMob / Google Mobile Ads SDK and links Google's partner-sites policy.
- [ ] Matches `store/data-safety.md` exactly.
- [ ] Contact email set (placeholder `{{SUPPORT_EMAIL}}` until the Founder creates one).
- [ ] Covers GDPR/UK GDPR (consent via UMP), CCPA/CPRA ("we do not sell" wording reviewed),
      and states the app is not directed to children under 13.

## 5. Store copy
- [ ] No third-party trademarks, no comparative claims about named competitors.
- [ ] No unverifiable superlatives, and no health/financial/legal claims.

## 6. Open matters
- [ ] No pending takedown, complaint or legal threat involving this app or name.
      (If there is one: STOP, and the Orchestrator runs `/escalate`.)

**Disclaimer line (required in the report):** "Automated pre-screen by an AI agent; not legal advice."

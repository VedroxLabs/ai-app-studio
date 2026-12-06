# Handoff 02: product-spec → asset-art + flutter-builder

- **App:** `host-folio` (Host Folio) · **Stage:** spec → art + build · **Date:** 2026-12-06

## Delivered
- `apps/host-folio/spec.md`: build spec covering 10 screens, the guard-first core loop, edition codes, data and 14 acceptance criteria. It binds U1–U7 (uniqueness pre-check) and HF-1–HF-12 (compliance pre-build).

## Definition of done (met?)
- [x] Uniqueness pre-check PASS; compliance pre-build PASS; premium model line in `studio/decisions/log.md` (2026-12-05).
- [x] The served-before/avoids guard is the core loop. Out-of-scope list (event-planner, recipe and alcohol features) stated.
- [x] Ads: none. Ads-free scaffold via `new_app.py --no-ads` on `packages/studio_base`. Zero release permissions required.
- [x] Data: nothing collected; only the pre-approved local guest data. Cloud backup excluded; encrypted backup file only.
- [x] Edition codes are cosmetic, offline-verified, never sold, capped at 300 + 600 Guest codes. Review codes are separate and unnumbered.
- [x] Builds and tests work with a throwaway test key. The real key (F-19) stays off the repo.
- [ ] `python3 scripts/validate_repo.py`: **not run** (product-spec had no shell). Orchestrator should run it before any commit.

## Open issues / risks
- `validate_repo.py` `FORBIDDEN_NAMES` does not catch an Ed25519 private key file. **platform-core**: add the key file pattern the edition tool uses (e.g. `\.hfkey$`, `\.pem$`) before the first key exists.
- Pure-Dart Argon2id/PBKDF2 at 600k iterations is slow on low-end phones, so it must run in an isolate with progress.
- Plugins for PDF, printing, share or SAF may merge permissions. Vet each merged release manifest. Any `tools:node="remove"` beyond the three set by `new_app.py` needs compliance sign-off.
- The Play reviewer needs a Review code signed with the real key, so the listing waits on F-19. The paid listing also waits on F-16.
- Trademark searches for "Host Folio" and "Founding Table" are due at legal-screen. Agents can't reach USPTO, WIPO or TMview, so expect new Founder search items then.
- Store copy limits (U2, U5, HF-8, HF-9) apply to growth-publisher later. They are not build items.

## Asks of the receiver
1. **asset-art:** create the following, and record every file and font licence in `apps/host-folio/ASSETS.md`.
   - **App icon:** a rimmed plate seen from above with an engraved monogram and a small off-centre gold numbered seal. Its silhouette must differ from Ghar Register's round register and Baithak Voice's record button. No glasses, bottles or alcohol.
   - **Monogram crest styles:** at least 8, built from geometric primitives. No real arms or royal, hotel or club crests.
   - **Card layouts:** at least 8 (2 each for menu, place and thank-you cards, plus 2 Founding-only). They must share no template with the Hisaab card or the story card.
   - **Seal artwork:** Founding, Guest and Review variants.
   - **Fonts:** bundled OFL serif and sans files.
   - **Store graphics:** feature graphic and screenshot direction based on the sample table.
   - **Palette:** linen #F5F1EA, navy #1B2340, gold #B08D57.
2. **flutter-builder:** set up and build the app as follows. Do not touch other apps' `app/` folders.
   - **Scaffold:** `python3 scripts/new_app.py host-folio --name "Host Folio" --kind app --no-ads`, using `studio_base` only. No fork of `studio_core`.
   - **Scope:** implement screens 1–10 and acceptance criteria 1–14.
   - **Edition tool:** write `tool/edition_tool.dart` with the caps and refusals in the spec. Generate test keys only in temp or scratch dirs, never in the repo. Make the release build fail without a real public key.
   - **Handback:** report the merged release manifest (expected: zero permissions), `pubspec.lock` ad/IAP-free evidence, and the exact one-line `keygen` command for the Founder (F-19). Return the build to product-spec for acceptance.

# QA release checklist

Owner: **qa**. Copy the results into `apps/<slug>/gates/qa.md`. Any failed item means FAIL.

## Automated (must be green)
- [ ] `dart format --set-exit-if-changed lib test`
- [ ] `flutter analyze`: zero issues
- [ ] `flutter test`: all pass, none skipped
- [ ] `flutter build apk --debug` succeeds (CI link: ____)
- [ ] `app-ci` emulator smoke test (manual dispatch) passes on API 24 and API 34

## Required tests exist
- [ ] App boots to the home screen (widget test)
- [ ] Every screen in `spec.md` is reachable
- [ ] Consent: `ConsentService` completes before `AdsService` initialises (unit test with fakes)
- [ ] No ad widget on the first screen of the first session
- [ ] Interstitial frequency cap respected (unit test on `AdsService`)
- [ ] Games: game boots and updates one tick, and a level can be loaded from JSON

## Manual / judgement
- [ ] Every acceptance criterion in `spec.md` checked (list them)
- [ ] Back button behaviour correct on every screen
- [ ] Text fits at the 1.3× system font scale. No overflow stripes
- [ ] Dark mode looks correct (if supported)
- [ ] Offline launch shows content or a friendly message, never a blank screen or crash
- [ ] Settings screen has a privacy policy link, privacy options (consent) and licences
- [ ] No placeholder text or debug UI

## Performance (games and heavy apps)
- [ ] Cold start under 3 s on an emulator low-end profile
- [ ] No jank warnings in a profile run of the core loop

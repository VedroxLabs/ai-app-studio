---
gate: qa
app: flyaway-ticket
verdict: PASS
reviewer: qa
date: 2026-12-11
attempt: 2
---

# QA gate: Flyaway Ticket (attempt 2)

## Verdict
**PASS.** Attempt 1 defects D1 (core loop bypassed) and D2 (back swallowed on the escape panel) are fixed and verified. The automated suite is green and my independent bot probe meets every target. Two device-only items remain owed (cold start, particle jank), as the Orchestrator directed. They do not block this gate.

Tested at origin HEAD 5dab198 (branch claude/project-thread-o8otn6) in a clean worktree, using the committed `packages/`. Changes since attempt 1 (b2794ef) in `lib/`: `play_screen.dart`, `title_screen.dart`, `chase.dart`, `chase_bot.dart`, `wind.dart`. No ad, consent or studio_core file changed.

## Automated
- [x] `dart format --set-exit-if-changed lib test tool`: 51 files, 0 changed
- [x] `flutter analyze`: no issues
- [x] `flutter test`: 95/95 passed, none skipped (attempt 1: 88)
- [x] Debug APK build: no Android SDK on the QA host, so CI. app-ci run 48803990429 (head 5dab198): build, release-manifest, emulator-smoke API 24 and API 34 all success. release-guard fails by design (placeholder policy URL, test IDs, debug signing); not a QA item.

## D1 re-measurement (Appendix A probe, extended to 60 Daily Wind dates)
Oracle = ChaseBot. d15 = the same bot with every press 0.25 s late. ratio = oracle catch time / escape time. The oracle caught all 90 runs (0 misses).

| Group | esc (s) | ratio min / mean | oracle avg stars | d15 avg stars | d15 3-star |
|---|---|---|---|---|---|
| (Chase 1 alone, authored) | 72 | 0.45 | 2 (32.7 s) | 2 | 0 |
| Market Row 1-6 | 52-72 | 0.17 / 0.25 | 2.83 | 2.83 | 5 of 6 |
| Tram Depot 7-12 | 56-66 | 0.41 / 0.43 | 2.00 | 1.83 | 0 |
| Old Arcade 13-18 | 60-71 | 0.42 / 0.45 | 2.17 | 1.83 | 1 |
| Dockside 19-24 | 56-66 | 0.46 / 0.50 | 2.00 | 1.67 | 0 |
| Ferry Steps 25-30 | 72-86 | 0.48 / 0.50 | 2.00 | 1.83 | 0 |
| Daily Wind, 60 dates | 60-88 | 0.17 / 0.42 | 2.25 | 1.92 | 10 |

Targets:
- Catch >= 35 % of escape time from Tram Depot on: **met**. The minimum is 0.41. The mean ratio rises by district (0.25, 0.43, 0.45, 0.50, 0.50).
- 0.25 s delayed bot averages <= 2 stars in Ferry Steps: **met** (1.83; the oracle itself scores 2.00).
- Chase 1 intro unchanged: **met**. Escape 72 s and catch 32.7 s (2 stars), both identical to attempt 1.
- Daily Wind: **met**. Every Tram Depot or later layout (48 of 60 dates) has ratio >= 0.35. The 11 dates below 0.35 are all Market Row layouts, which have no 35 % requirement. The oracle caught all of them. The shipped `difficulty_test.dart` also enforces the bands on 10 seeds per district.
- Escape times: all chases 52-86 s and all Daily Wind dates 60-88 s, inside the spec's 45-90 s.
- Fairness and softlock: AC 5 (tells with 1.0-2.0 s lead) and AC 7 (oracle catches every chase) tests are green. No uncatchable chase in 90 runs. Delayed bots sometimes miss (0.25 s: 1 of 30 plus 2 Daily dates; 0.40 s: many). That is expected for late presses and is not a softlock, because a missed chase ends in a normal escape with Results and retry.

## D2 re-verification
`rewarded_test.dart` "back on the escape panel = Let it go: lands on Results" passes. PopScope now treats back as Let it go while the panel is open. Back behaviour elsewhere is unchanged.

## Decision recorded (Orchestrator, 2026-12-11)
**Accepted trade-off: 3 stars is unreachable in Ferry Steps.** In my probe, the oracle bot (perfect input) scores at most 2 stars in all six Ferry Steps chases, and delayed bots score no higher. The Orchestrator accepts this builder trade-off. The spec's star thresholds are unchanged. Tram Depot and Dockside also cap the oracle at 2 stars. Market Row is the easy district, where 3 stars is common (5 of 6 chases, oracle and delayed bot alike).

## Rules unaffected
- Rewarded (Second Wind, Slow-mo ghost) runs only through `runRewarded`, and Second Wind is offered only after the chase has ended. Interstitials fire only on leaving Results, every 3rd chase, >= 180 s apart, never in session 1, never mid-chase. Banners are hidden in the first session. All of this is covered by `ads_policy_test`, `rewarded_test` and the banner sweep, all green. The ad and consent code is untouched since attempt 1.
- Title overlap fix (`title_screen.dart`): covered by `screens_test`, green. Font scale 1.3 sweep green.

## Merged release permissions (release APK, CI release-manifest)
Standard AdMob set plus the DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION:
- `android.permission.INTERNET`
- `android.permission.ACCESS_NETWORK_STATE`
- `android.permission.WAKE_LOCK`
- `android.permission.FOREGROUND_SERVICE`
- `com.google.android.gms.permission.AD_ID`
- `android.permission.ACCESS_ADSERVICES_AD_ID`
- `android.permission.ACCESS_ADSERVICES_ATTRIBUTION`
- `com.vedroxlabs.flyaway_ticket.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (an androidx-injected signature permission for the app's own receivers)

No location, storage, camera, contacts or microphone permission. Consistent with data minimisation.

## Acceptance criteria
AC 1-12: **pass**, unchanged from attempt 1 (copy, art, tells, rules, content, first 60 s, ads, audio). Delta checks: the AC 5 and AC 7 tests are green after the retune. The first-60-seconds test is green, so there is still no escape before 60 s in chase 1 (chase 1 is unchanged). AC 9 ad rules are re-verified above.
AC 13 (performance and safety): **partial, owed**. The host test (sim + paint <= 4 ms per frame, zero-allocation sim) passes. Cold start < 3 s on a low-end profile and a particle-jank profile run need a device or emulator with an Android SDK, which the QA host lacks. The CI emulator smoke only proves launch and 20 s survival on API 24 and 34. **Owed device checks:** (1) cold start, (2) particle jank, (3) hands-on play of chases 1, 7, 13, 19, 25 and one Daily Wind. These carry to the Firebase Test Lab step after the Founder creates Firebase. They are not a defect against the builder.
AC 14 (checklists/qa-release.md): pass, except the owed device items above.

## Defects
None open. D1 and D2 are closed.

## Appendix A: probe used
Same as attempt 1 (below), extended to loop over `diskContent.daily(...)` for 60 dates and to print `ratio`.

---

# Attempt 1 record (superseded, FAIL)


## Attempt 1 verdict
**FAIL**: the automated suite is green and the ad rules hold, but the bot simulation shows that the core loop is bypassed. Every chase can be caught for ★★★ in about 6–16 s, before or at the first gust. The difficulty curve is flat, so the spec's "read the tells" loop and the district progression never come into play. There is also one back-button defect.

Tested at origin HEAD b2794ef in a clean worktree, using the committed `packages/`. The app code is identical to the CI commit 9d76a21: only the handoff file changed since then.

## Checklist results (checklists/qa-release.md)
### Automated
- [x] `dart format --set-exit-if-changed lib test tool`: 0 of 50 files changed
- [x] `flutter analyze`: no issues
- [x] `flutter test`: 88/88 passed, none skipped. "Skip jumps past the opening flip" is a test name, not a skipped test.
- [x] `flutter build apk --debug`: there is no Android SDK on the QA host, so I used CI instead. app-ci run 47764919690 (workflow_dispatch, head 9d76a21): build (debug + release) success
- [x] app-ci emulator smoke: API 24 success, API 34 success. release-guard fails by design (placeholder policy URL, test IDs, debug signing); it is not a QA item.

### Required tests exist
- [x] App boots to Title (`screens_test`, `first_60_seconds_test`)
- [x] Every spec screen is reachable: Title, District map, Chase, Results, Settings (`screens_test`, `first_60_seconds_test`)
- [x] Consent completes before ads initialise (`ads_policy_test` "consent completes before the ads SDK initialises")
- [x] No ad widget on the first screen of the first session (`ads_policy_test` "Title: none in the first session")
- [x] Interstitial cap: every 3rd chase, ≥ 180 s apart, never in session 1, never mid-chase (`ads_policy_test`)
- [x] Game boots and ticks, and levels load from JSON (`game_test`, `performance_test`, `chases_test`)

### Manual / judgement
- [!] Every AC checked: see below. AC 1–13 pass on their wording. The playability defect D1 sits outside their literal wording but breaks the spec's core loop and difficulty curve.
- [!] Back button: correct on Title, Map, Settings, Chase (pause / resume), Results (600 ms gate, then Menu) and the ad-loading dialog (cancels the ad). **It is swallowed on the chase's escape panel (D2).**
- [x] 1.3× font scale: covered by the banner sweep (4 sizes × scales 1.0 / 1.3, including escaped Results); no overflow
- n/a Dark mode: the app is dark-only (`ThemeMode.dark`)
- [x] Offline launch: everything is local. A failed asset load shows `Strings.loadFailed`, never a blank screen
- [x] Settings: privacy policy, privacy options (UMP), licences, credits (studio tiles)
- [x] No placeholder or debug UI (`debugShowCheckedModeBanner: false`). The placeholder policy URL is a release-guard item.

### Performance
- [ ] Cold start < 3 s on a low-end emulator profile: **not measured**. There is no Android SDK or device on the QA host. The CI smoke only proves launch plus 20 s survival.
- [ ] Profile run free of jank with particles on: **not measured**, same reason. The host test shows sim + paint ≤ 4 ms per frame with no batch overflow (`performance_test`). Carry this item to attempt 2.

## Acceptance criteria (spec.md)
1. Band [C1]: **pass**. "QUILLFEN" exists only in the generated `lib/theme/ft_ticket_text.dart` (`kTicketBand` / `kTicketLine`), `assets/ticket_text.json` and the copy test. No other literal is in `lib/`, and no "Tide" or "Tides" anywhere. The web check is closed in characters.md (2026-12-07).
2. Post vault [C2]: **pass**. Lamps appear only in `Chase.lamps` (parse) and `chase_painter.dart` as `lamp_*_scenery` tiles; `chase_sim.dart` never reads them. Vaults happen only at bollards and crate stacks, with the `vault_hands` snap. There are no rain, umbrella or dance assets (scan). The icon is a ticket only.
3. Ticket [C3]: **pass**. A pixel check of `ticket.png` found only pink #F25C8A, cream #F4E9D0, pink-dark #B8406A and teal #5EC4C9, with 0 % yellow or gold pixels. `ticket_card_text.png` is dusk violet only. `mustard` is never used in `features/` or `game/`. The icon and feature graphic have ≤ 0.1 % yellow-hue pixels. No golden, chocolate or brand strings.
4. No rubber-banding: **pass**. `wind_test` checks identical trajectories for two input scripts, and that the gap meter equals the true distance. Code review agrees: `TicketPath.compute(plan)` runs once at construction.
5. Tells: **pass**. The test covers 30 chases plus 10 Daily Wind seeds, with leads of 1.0–2.0 s.
6. Rules: **pass**. Lunge, ring, stumble, river line, stars and score (`rules_test`).
7. Content: **pass** on the AC's wording. 30 files, lanes, vault reach and the oracle bot catches every chase. The Market Row roof deviation was accepted on 2026-12-07.
8. First 60 s: **pass**. Cold start to chase 1 to Results, no escape before 60 s, no ad in session 1.
9. Ads: **pass**. No ad widget on the chase screen or over the field. The interstitial fires only on leaving Results, every 3rd chase, ≥ 180 s apart (checked in AdBreaks and again in the studio_core pacer), never in session 1. Banners: `ContentBanner` with `hideInFirstSession: true` on Title, Map and Results, ≥ 32 dp clearance in the sweep. Rewarded ads run only through `runRewarded`: offer sheet, then "Watch ad" / "Not now" (equal 168 dp width, 32 dp gap), then a loading dialog with Cancel and back-to-cancel, then the studio_core 10 s load timeout and "No ad right now". Nothing is stored and there is no currency. Second Wind is offered only once the chase has ended (escaped, sim finished, game halted), so no ad plays during a chase. None of the accepted deviations breaks a studio ad rule.
10. Copy [C4, C6]: **pass** (`copy_and_assets_test` scan).
11. Art [C5, C7]: **pass** (ASSETS.md rows, palette test, faceless sprites).
12. Audio: **pass** (`audio_test`: toggles and background pause; the builder re-rendered byte-identically on 2026-12-07).
13. Performance and safety: **partial**. The boot-and-tick test and the zero-allocation sim pass on the host. The low-end 60 fps device run was not done (see Performance).
14. checklists/qa-release.md: **fail** (D1, D2, plus the two open performance items).

## Evidence
- `flutter test -r expanded`: "+88: All tests passed!"
- `gh run view 47764919690`: detect / build / release-manifest / emulator-smoke 24 / emulator-smoke 34 success; release-guard failure (by design)
- Difficulty probe (Appendix A), run on the shipped chase files. "esc" = seconds until the ticket reaches the river with no input. Oracle = `ChaseBot`. d15 / d24 = the same bot with every press delivered 0.25 s / 0.40 s late (a rough stand-in for human reaction). "catchable" = share of the run in which the ticket sits at a lunge-reachable height for some lane.

  | Chases | esc (s) | oracle catch (s), ★ | d15 catch (s), ★ | d24 misses | catchable |
  |---|---|---|---|---|---|
  | 1 (authored) | 72 | 32.7, ★★ | 33.1, ★★ | 0 | 49 % |
  | 2–6 Market Row | 52–60 | 7.4–12.7, all ★★★ | 7.9–23.7, ★★/★★★ | 0/5 | 65–72 % |
  | 7–12 Tram Depot | 56–66 | 10.4–16.1, all ★★★ | 14.0–23.5 | 4/6 | 54–70 % |
  | 13–18 Old Arcade | 60–70 | 7.2–10.0, all ★★★ | 8.0–14.2, all ★★★ | 0/6 | 65–90 % |
  | 19–24 Dockside | 55–66 | 6.0–10.4, all ★★★ | 7.5–20.7, all ★★★ | 0/6 | 46–70 % |
  | 25–30 Ferry Steps | 72–86 | 8.2–11.5, all ★★★ | 12.9–31.1, all ★★★ | 3/6 | 50–66 % |

  Delay 0.25 s: 0/30 misses, and 29/30 chases still get ★★★. The start gap is 15–22 m and sprint is 10.5 m/s against a ticket at 5–6.5 m/s, so the gap closes in about 4 s. Gusts started before the oracle's catch: 0 or 1 in 29/30 chases (2 in chase 12). The first gust comes at 5.5–8 s. Daily Wind over 60 dates: escape in 56–88 s, oracle catches all of them.
- Code read: `play_screen.dart` `PopScope.onPopInvokedWithResult` calls `_pause()`, which returns at once while `_escapePanel` is true.

## Defects
1. **D1. Core loop bypassed; flat difficulty curve.** In every chase except chase 1, the ticket starts 15–22 m ahead and drifts at a lunge-reachable height 46–90 % of the time. Sprinting catches it in about 6–16 s, before or at the first gust, with ★★★ (≥ 60 % river left) in 29/30 chases, even with a 0.25 s input delay. Tells, eddies, crosswinds and double gusts almost never matter. Ferry Steps (chases 25–30) is no harder than Market Row. Stars do not separate players. This contradicts spec "Goal" (read the wind to be under the ticket *when it dips*), "Core loop", the difficulty table, and "A chase lasts 45–90 s".
   **Remediation:**
   (a) Keep the ticket above reach height between gust or eddy dips, so catch windows open mainly after a telegraphed gust or eddy, and shrink in number and length by district.
   (b) Start no catch window before the first gust's tell has played.
   (c) Retune start gap, ticket base speed and windows so that, on the shipped seeds, the oracle bot's catch time is ≥ 35 % of the escape time from Tram Depot onwards and rises by district on average. The 0.25 s-delay bot should average ★★ or less in Ferry Steps, and every chase must stay catchable by the oracle bot.
   (d) Add these bands as a content test next to `chases_test.dart` (Appendix A shows how to build the delayed bot), and keep the AC 5 and AC 7 tests green. Daily Wind must meet the same bands for 10 seeds.
   → owner: game-builder
2. **D2. Back is swallowed on the escape panel.** After an escape with Second Wind available, Android back does nothing (`_pause()` returns early while `_escapePanel` is true). **Remediation:** in `PlayScreen`'s `PopScope`, when `_escapePanel` is true, treat back as "Let it go" (`_escapePanel = false; _finish()`). Add a widget test: escape, then back, lands on Results. → owner: game-builder

## Notes
- Next attempt also needs the two performance items: cold start < 3 s and a profile run with particles on, on a low-end emulator profile. They need the app-ci emulator or a device; the QA host has no Android SDK. A hands-on play pass of chases 1, 7, 13, 19, 25 and one Daily Wind (handoff ask 2) is still open for the same reason. The bot figures above stand in for it.
- The accepted deviations (offer wording, counter, Market Row lanes, hop and alley leap, chase 1 authoring, intro flip, Daily layouts) break no AC or studio ad rule. Rewarded Second Wind and Slow-mo ghost can appear in session 1. The spec allows this: only banners and interstitials are barred in session 1, and both are user-initiated.
- I left the worktree's `packages/` untouched. The app was verified against the committed `packages/`.

## Appendix A: QA probe test (not committed; drop into `app/test/qa/` to run)
```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:flyaway_ticket/game/engine/chase.dart';
import 'package:flyaway_ticket/game/engine/chase_bot.dart';
import 'package:flyaway_ticket/game/engine/chase_sim.dart';
import 'package:flyaway_ticket/game/engine/tuning.dart';

import '../disk.dart';

/// ChaseBot whose presses reach the sim [delayTicks] steps late.
ChaseSim runDelayed(ChaseSim sim, int delayTicks) {
  final bot = ChaseBot();
  sim.skipIntro();
  final q = <List<bool>>[];
  while (!sim.finished && sim.time < Tuning.maxSeconds) {
    bot.drive(sim);
    final c = sim.controls;
    q.add([c.left, c.right, c.up, c.down, c.lunge]);
    final a = q.length > delayTicks
        ? q[q.length - 1 - delayTicks]
        : [false, false, false, false, false];
    c..left = a[0]..right = a[1]..up = a[2]..down = a[3]..lunge = a[4];
    sim.advance(Tuning.step);
    sim.clearEvents();
  }
  return sim;
}

double escapeTime(Chase c) {
  final s = ChaseSim(c)..skipIntro();
  while (!s.finished && s.time < Tuning.maxSeconds) {
    s.advance(Tuning.step);
    s.clearEvents();
  }
  return s.time;
}

double catchableShare(Chase c) {
  final s = ChaseSim(c);
  final end = escapeTime(c);
  var hit = 0, n = 0;
  for (var t = Tuning.introSeconds; t < end; t += 0.1) {
    final y = s.path.yAt(t);
    n++;
    if (Tuning.laneFeet.any(
        (f) => (f + Tuning.reach1Y - y).abs() <= Tuning.reachRadius)) hit++;
  }
  return n == 0 ? 0 : hit / n;
}

void main() {
  test('QA difficulty probe', () {
    for (final c in diskContent.chases) {
      final o = runBot(ChaseSim(c));
      final d15 = runDelayed(ChaseSim(c), 15);
      final d24 = runDelayed(ChaseSim(c), 24);
      final gustsBefore = o.plan.gusts.where((g) => g.t0 < o.endTime).length;
      // ignore: avoid_print
      print('${c.id} esc=${escapeTime(c).toStringAsFixed(1)} '
          'oracle=${o.endTime.toStringAsFixed(1)}/${o.stars} '
          'd15=${d15.caught ? d15.endTime.toStringAsFixed(1) : 'MISS'}/${d15.stars} '
          'd24=${d24.caught ? 'ok' : 'MISS'} gap0=${(ChaseSim(c)..skipIntro()).gapMetres.toStringAsFixed(1)} '
          'gustsBefore=$gustsBefore catchable=${(catchableShare(c) * 100).round()}%');
    }
  });
}
```

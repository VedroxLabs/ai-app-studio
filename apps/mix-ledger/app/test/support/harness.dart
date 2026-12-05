import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mix_ledger/app/studio_app.dart';
import 'package:mix_ledger/features/engine/batch.dart';
import 'package:mix_ledger/features/reminders/reminders.dart';
import 'package:mix_ledger/features/storage/ledger_store.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

/// The fixed "now" of most tests: 5 Dec 2026, 10:00 local.
DateTime testNow = DateTime(2026, 12, 5, 10);

/// Fake monotonic clock for the clip-test stopwatch.
Duration fakeMonotonic = Duration.zero;

/// The ledger folder of the running test.
late Directory ledgerDir;

Directory useTempLedgerDirectory() {
  ledgerDir = Directory.systemTemp.createTempSync('mix_ledger_test_');
  LedgerStore.directory = () async => ledgerDir;
  return ledgerDir;
}

/// Fresh mock shared_preferences, an empty ledger folder and the default
/// clocks.
void resetStorage([Map<String, Object> prefs = const {}]) {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues(prefs);
  useTempLedgerDirectory();
  testNow = DateTime(2026, 12, 5, 10);
  fakeMonotonic = Duration.zero;
}

/// Writes [batches] as the stored ledger, as if a previous run saved them.
void seedLedger(List<Batch> batches) {
  final next = batches.fold(0, (m, b) => b.id > m ? b.id : m) + 1;
  File('${ledgerDir.path}/${LedgerStore.fileName}').writeAsStringSync(
    jsonEncode({
      'version': 1,
      'nextId': next,
      'batches': [for (final b in batches) b.toJson()],
    }),
  );
}

class ScheduledReminder {
  ScheduledReminder(this.id, this.at, this.body);
  final int id;
  final DateTime at;
  final String body;
}

class FakeReminderScheduler implements ReminderScheduler {
  FakeReminderScheduler({this.grant = true});

  bool grant;
  int permissionRequests = 0;
  final Map<int, ScheduledReminder> scheduled = {};
  final List<int> cancelled = [];

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return grant;
  }

  @override
  Future<void> schedule({
    required int id,
    required DateTime at,
    required String title,
    required String body,
  }) async {
    scheduled[id] = ScheduledReminder(id, at, body);
  }

  @override
  Future<void> cancel(int id) async {
    scheduled.remove(id);
    cancelled.add(id);
  }
}

Future<StudioServices> readyServices({
  bool firstSession = false,
  InterstitialPacer? pacer,
}) async {
  final base = fakeStudioServices(firstSession: firstSession);
  final services = pacer == null
      ? base
      : StudioServices(
          consent: base.consent,
          ads: FakeAdsService(pacer: pacer),
          analytics: base.analytics,
          session: base.session,
          privacyPolicyUrl: base.privacyPolicyUrl,
        );
  await services.ads.initialize();
  return services;
}

FakeAdsService adsOf(StudioServices s) => s.ads as FakeAdsService;

Future<void> boot(
  WidgetTester tester, [
  StudioServices? services,
  ReminderScheduler? reminders,
]) async {
  await tester.pumpWidget(
    StudioApp(
      services: services ?? await readyServices(),
      reminderScheduler: reminders,
      clock: () => testNow,
      monotonic: () => fakeMonotonic,
    ),
  );
  await tester.pumpAndSettle();
}

/// Restarts the app on the same storage.
Future<void> restart(
  WidgetTester tester, [
  StudioServices? services,
  ReminderScheduler? reminders,
]) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pumpAndSettle();
  SharedPreferences.resetStatic();
  await boot(tester, services, reminders);
}

/// Phone size in logical pixels with a text scale.
void setPhone(WidgetTester tester, Size size, {double textScale = 1.3}) {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// The topmost screen's main vertical list (not a text field's scroller).
Finder mainList() => find
    .byElementPredicate(
      (e) =>
          e.widget is Scrollable &&
          (e.widget as Scrollable).axisDirection == AxisDirection.down &&
          e.findAncestorWidgetOfExactType<EditableText>() == null,
    )
    .last;

Future<void> reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    tester.state<ScrollableState>(mainList()).position.jumpTo(0);
    await tester.pumpAndSettle();
  }
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, 200, scrollable: mainList());
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
}

Future<void> tapFinder(WidgetTester tester, Finder finder) async {
  await reveal(tester, finder);
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> tapKey(WidgetTester tester, String key) =>
    tapFinder(tester, find.byKey(Key(key)));

Future<void> enter(WidgetTester tester, String key, String text) async {
  final f = find.byKey(Key(key));
  await reveal(tester, f);
  await tester.enterText(f, text);
  await tester.pumpAndSettle();
}

Future<void> back(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pumpAndSettle();
}

String textOf(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

/// Errors shown by the TextField with [key].
String? errorOf(WidgetTester tester, String key) =>
    tester.widget<TextField>(find.byKey(Key(key))).decoration?.errorText;

Future<void> openMenu(WidgetTester tester, String item) async {
  await tester.tap(find.byKey(const Key('overflow')));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(Key('menu-$item')));
  await tester.pumpAndSettle();
}

/// Batches → Mix a batch → fill → Save. Fields not given stay empty.
Future<void> createBatch(
  WidgetTester tester, {
  String label = 'Dev A',
  String type = 'developer',
  String? base,
  String? rule,
  Map<String, String> fields = const {},
  bool oneShot = false,
}) async {
  await tapKey(tester, 'mix-batch');
  await tapKey(tester, 'type-$type');
  await enter(tester, 'field-label', label);
  if (oneShot) await tapKey(tester, 'mode-oneshot');
  if (base != null) await enter(tester, 'field-base', base);
  if (rule != null) await tapKey(tester, 'rule-$rule');
  for (final e in fields.entries) {
    await enter(tester, 'field-${e.key}', e.value);
  }
  await tapKey(tester, 'save-batch');
}

/// A developer batch for direct seeding.
Batch devBatch({
  int id = 1,
  String label = 'Dev A',
  int? capacityCenti,
  int? shelfDays,
  DateTime? mixed,
}) => Batch(
  id: id,
  type: BathType.developer,
  label: label,
  mixed: mixed ?? DateTime(2026, 12, 1),
  capacityCenti: capacityCenti,
  shelfDays: shelfDays,
  baseSec: 390,
);

/// Logs one run in the open Detail: [pieces] is format id → count.
Future<void> logRun(WidgetTester tester, Map<String, int> pieces) async {
  await tapKey(tester, 'log-run');
  for (final e in pieces.entries) {
    for (var i = 0; i < e.value; i++) {
      await tapKey(tester, 'inc-${e.key}');
    }
  }
  await tapKey(tester, 'save-run');
}

Future<void> openBatch(WidgetTester tester, int id) =>
    tapKey(tester, 'batch-$id');

final Finder tappables = find.byWidgetPredicate(
  (w) =>
      w is ButtonStyleButton ||
      w is FloatingActionButton ||
      w is InkWell ||
      w is IconButton,
);

/// Checks the visible part of the reserved 320 x 50 banner area against every
/// visible tappable element inside [list] and the pinned bottom bar: at least
/// [ContentBanner.gap] apart, with a divider between. False when the banner
/// is not on screen. App-bar actions sit above the list viewport and are
/// out of scope (as in hook-across).
bool checkBannerClear(WidgetTester tester, Finder list, Rect viewport) {
  final area = find.byKey(ContentBanner.areaKey);
  if (area.evaluate().isEmpty) return false;
  final full = tester.getRect(area);
  expect(full.size, ContentBanner.size);
  final banner = full.intersect(viewport);
  if (banner.width <= 0 || banner.height <= 0) return false;
  final appBar = tester.getRect(find.byType(AppBar).last);

  final dividerFinder = find.byType(Divider);
  final dividers = [
    for (var i = 0; i < dividerFinder.evaluate().length; i++)
      tester.getRect(dividerFinder.at(i)),
  ];
  final inList = find
      .descendant(of: list, matching: tappables)
      .evaluate()
      .toSet();
  final all = tappables.evaluate().toList();
  var i = 0;
  for (final e in all) {
    var r = tester.getRect(tappables.at(i++));
    if (r.bottom <= appBar.bottom) continue; // app bar
    if (inList.contains(e)) r = r.intersect(viewport);
    if (r.width <= 0 || r.height <= 0) continue;
    final below = r.top >= banner.bottom;
    final gap = below ? r.top - banner.bottom : banner.top - r.bottom;
    expect(gap, greaterThanOrEqualTo(ContentBanner.gap), reason: '${e.widget}');
    final lo = below ? banner.bottom : r.bottom;
    final hi = below ? r.top : banner.top;
    expect(
      dividers.any((d) => d.center.dy >= lo && d.center.dy <= hi),
      isTrue,
      reason: 'no divider between banner and ${e.widget}',
    );
  }
  return true;
}

/// Sweeps every scroll position in 10 dp steps, end to top.
Future<void> expectBannerClearWhileScrolling(WidgetTester tester) async {
  final l = mainList();
  final position = tester.state<ScrollableState>(l).position;
  for (var k = 0; k < 20; k++) {
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();
  }
  final viewport = tester.getRect(l);
  var checked = 0;
  for (var p = position.pixels; ; p -= 10) {
    position.jumpTo(p < 0 ? 0 : p);
    await tester.pump();
    if (checkBannerClear(tester, l, viewport)) checked++;
    if (p <= 0) break;
  }
  expect(checked, greaterThan(0), reason: 'banner never came into view');
}

/// Closes the open bottom sheet like the system back button.
Future<void> closeSheet(WidgetTester tester) async {
  await tester.binding.handlePopRoute();
  await tester.pumpAndSettle();
}

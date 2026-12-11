import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinhole_bench/app/studio_app.dart';
import 'package:pinhole_bench/features/engine/optics.dart';
import 'package:pinhole_bench/features/engine/reciprocity.dart';
import 'package:pinhole_bench/features/platform/device.dart';
import 'package:pinhole_bench/features/storage/app_store.dart';
import 'package:pinhole_bench/features/storage/models.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

/// Mutable wall clock.
class FakeClock {
  FakeClock([DateTime? start]) : now = start ?? DateTime(2026, 12, 5, 10);
  DateTime now;
  DateTime call() => now;
  void advance(Duration d) => now = now.add(d);
}

class FakeHaptics implements Haptics {
  final List<DateTime> cues = [];
  FakeClock? clock;
  @override
  Future<void> cue() async => cues.add(clock?.now ?? DateTime.now());
}

class FakeScreen implements ScreenAwake {
  final List<bool> calls = [];
  bool get isOn => calls.isNotEmpty && calls.last;
  @override
  Future<void> keepOn(bool on) async => calls.add(on);
}

class FakeReminders implements ReminderScheduler {
  final Map<int, DateTime> scheduled = {};
  final List<String> log = [];
  bool grant = true;
  int permissionRequests = 0;
  @override
  bool get isAvailable => true;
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
    scheduled[id] = at;
    log.add('schedule $id $at');
  }

  @override
  Future<void> cancel(int id) async {
    scheduled.remove(id);
    log.add('cancel $id');
  }
}

/// Seams of the running test (reset by [boot]).
late FakeClock clock;
late FakeHaptics haptics;
late FakeScreen screen;
late FakeReminders reminders;

Directory? _dataDir;

/// Points [AppStore] at a new, empty temporary folder.
Directory useTempDataDirectory() {
  final dir = Directory.systemTemp.createTempSync('needle_hour_test_');
  _dataDir = dir;
  AppStore.directory = () async => dir;
  return dir;
}

File get dataFile =>
    File('${_dataDir!.path}${Platform.pathSeparator}${AppStore.fileName}');

/// Fresh storage (and optional seed data written as the app would).
void resetData({
  List<Camera> cameras = const [],
  List<Film> films = const [],
  List<Frame> frames = const [],
  List<SolarCard> solar = const [],
}) {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues({});
  useTempDataDirectory();
  if (cameras.isEmpty && films.isEmpty && frames.isEmpty && solar.isEmpty) {
    return;
  }
  dataFile.writeAsStringSync(
    '{"version":1,'
    '"cameras":${_enc([for (final c in cameras) c.toJson()])},'
    '"films":${_enc([for (final f in films) f.toJson()])},'
    '"frames":${_enc([for (final f in frames) f.toJson()])},'
    '"solar":${_enc([for (final s in solar) s.toJson()])}}',
  );
}

String _enc(Object o) => jsonEncode(o);

/// Sample cameras.
Camera camera50({
  String id = 'c50',
  String name = 'Tin 50',
  String formatId = '135',
  double w = 36,
  double h = 24,
}) => Camera(
  id: id,
  name: name,
  focalMm: 50,
  formatId: formatId,
  widthMm: w,
  heightMm: h,
  constantKind: ConstantKind.rayleigh,
  constant: 1.9,
  mode: HoleMode.design,
);

/// Camera f = 40 mm, measured Ø 0.25 mm (f/160), from AC 5.
Camera camera40({String id = 'c40'}) => const Camera(
  id: 'c40',
  name: 'Box 40',
  focalMm: 40,
  formatId: '6x6',
  widthMm: 56,
  heightMm: 56,
  constantKind: ConstantKind.rayleigh,
  constant: 1.9,
  mode: HoleMode.measured,
  measuredMm: 0.25,
);

Film film({
  String id = 'f1',
  String name = 'My film',
  int iso = 100,
  Reciprocity r = const Reciprocity.none(),
}) => Film(id: id, name: name, iso: iso, reciprocity: r);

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
  WidgetTester tester,
  StudioServices services, {
  FakeClock? withClock,
  bool keepSeams = false,
  ReminderScheduler? reminderScheduler,
}) async {
  if (!keepSeams) {
    clock = withClock ?? FakeClock();
    haptics = FakeHaptics()..clock = clock;
    screen = FakeScreen();
    reminders = FakeReminders();
  }
  await tester.pumpWidget(
    StudioApp(
      services: services,
      clock: clock.call,
      haptics: haptics,
      screen: screen,
      reminders: reminderScheduler ?? reminders,
    ),
  );
  await tester.pumpAndSettle();
}

/// Restarts the app on the same storage (same clock and fakes).
Future<void> restart(WidgetTester tester, {StudioServices? services}) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump();
  SharedPreferences.resetStatic();
  await boot(tester, services ?? await readyServices(), keepSeams: true);
}

/// Phone size in logical pixels with a text scale.
void setPhone(WidgetTester tester, Size size, {double textScale = 1.3}) {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// The screen's main vertical list (not a scroller inside a text field).
Finder mainList() => find
    .byElementPredicate(
      (e) =>
          e.widget is Scrollable &&
          (e.widget as Scrollable).axisDirection == AxisDirection.down &&
          e.findAncestorWidgetOfExactType<EditableText>() == null,
    )
    .first;

Future<void> reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    // Lazy lists dispose items scrolled far away: start from the top.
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

/// Picks [label] from the dropdown with [key].
Future<void> choose(WidgetTester tester, String key, String label) async {
  await tapKey(tester, key);
  await tester.tap(find.text(label).last);
  await tester.pumpAndSettle();
}

/// Scrolls to [key] and reads its text.
Future<String> readText(WidgetTester tester, String key) async {
  await reveal(tester, find.byKey(Key(key)));
  return textOf(tester, key);
}

String textOf(WidgetTester tester, String key) =>
    tester.widget<Text>(find.byKey(Key(key))).data!;

Future<void> back(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pumpAndSettle();
}

Future<void> scrollToEnd(WidgetTester tester, {Finder? list}) async {
  final l = list ?? mainList();
  for (var i = 0; i < 12; i++) {
    await tester.drag(l, const Offset(0, -1500));
    await tester.pumpAndSettle();
  }
}

/// Everything a user can tap.
final tappables = find.byWidgetPredicate(
  (w) =>
      w is ButtonStyleButton ||
      w is FloatingActionButton ||
      w is IconButton ||
      w is TextField ||
      w is PopupMenuButton ||
      w is InkWell ||
      w is SegmentedButton ||
      w is Switch,
);

/// Checks the visible part of the reserved banner area against every
/// visible tappable: at least [ContentBanner.gap] apart, with a divider in
/// between. Returns false when no part of the banner is on screen.
bool checkBannerClear(WidgetTester tester, Finder list, Rect viewport) {
  final area = find.byKey(ContentBanner.areaKey);
  if (area.evaluate().isEmpty) return false;
  final full = tester.getRect(area);
  expect(full.size, ContentBanner.size);
  final banner = full.intersect(viewport);
  if (banner.width <= 0 || banner.height <= 0) return false;

  final inList = find
      .descendant(of: list, matching: tappables)
      .evaluate()
      .toSet();
  final dividerFinder = find.byType(Divider);
  final dividers = [
    for (var i = 0; i < dividerFinder.evaluate().length; i++)
      tester.getRect(dividerFinder.at(i)),
  ];
  final all = tappables.evaluate().toList();
  for (var i = 0; i < all.length; i++) {
    final e = all[i];
    // Banner internals are not app tappables.
    if (e.findAncestorWidgetOfExactType<BannerSlot>() != null) continue;
    var r = tester.getRect(tappables.at(i));
    if (inList.contains(e)) r = r.intersect(viewport);
    if (r.width <= 0 || r.height <= 0) continue;
    // Nested pieces of one control (e.g. the InkWell inside a button).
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

/// Sweeps every scroll position in 10 dp steps and checks the banner.
Future<void> expectBannerClearWhileScrolling(
  WidgetTester tester, {
  Finder? list,
}) async {
  final l = list ?? mainList();
  await scrollToEnd(tester, list: l);
  final position = tester.state<ScrollableState>(l).position;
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

/// Clears cached asset futures between tests.
void clearAssets() => rootBundle.clear();

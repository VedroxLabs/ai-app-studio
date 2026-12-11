import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_across/app/studio_app.dart';
import 'package:hook_across/features/share/share_channel.dart';
import 'package:hook_across/features/storage/app_store.dart';
import 'package:material_ui/material_ui.dart'
    show ButtonStyleButton, Divider, FloatingActionButton;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

/// Share channel double: [pending] is handed out once; [shared] records
/// the share sheet.
class FakeShareChannel implements ShareChannel {
  FakeShareChannel({this.pending});

  String? pending;
  final List<String> shared = [];
  final _ready = StreamController<void>.broadcast();

  /// Simulates a share while the app is running.
  void shareIn(String text) {
    pending = text;
    _ready.add(null);
  }

  @override
  Stream<void> get pendingTextReady => _ready.stream;

  @override
  Future<String?> takePendingText() async {
    final t = pending;
    pending = null;
    return t;
  }

  @override
  Future<bool> shareText(String text) async {
    shared.add(text);
    return true;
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

/// Fresh mock shared_preferences and a fresh folder for pattern bodies.
void resetPrefs([Map<String, Object> values = const {}]) {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues(values);
  useTempPatternsDirectory();
}

/// Points [AppStore] at a new, empty temporary folder for pattern bodies.
Directory useTempPatternsDirectory() {
  final dir = Directory.systemTemp.createTempSync('hook_across_test_');
  AppStore.patternsDirectory = () async => dir;
  return dir;
}

/// Clipboard double on the platform channel: [text] is what Paste reads,
/// [writes] records Copy.
class FakeClipboard {
  String? text;
  final List<String> writes = [];
}

/// The clipboard of the running test (reset by [boot]).
FakeClipboard clipboard = FakeClipboard();

Future<void> boot(
  WidgetTester tester,
  StudioServices services, {
  ShareChannel? share,
  String? clipboardText,
}) async {
  clipboard = FakeClipboard()..text = clipboardText;
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
    SystemChannels.platform,
    (call) async {
      switch (call.method) {
        case 'Clipboard.getData':
          final t = clipboard.text;
          return t == null ? null : <String, Object>{'text': t};
        case 'Clipboard.setData':
          clipboard.writes.add((call.arguments as Map)['text'] as String);
          return null;
        case 'Clipboard.hasStrings':
          return <String, Object>{'value': clipboard.text != null};
      }
      return null;
    },
  );
  addTearDown(
    () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      SystemChannels.platform,
      null,
    ),
  );
  await tester.pumpWidget(
    StudioApp(services: services, share: share ?? FakeShareChannel()),
  );
  await tester.pumpAndSettle();
}

/// Restarts the app on the same (mock) storage.
Future<void> restart(WidgetTester tester, {ShareChannel? share}) async {
  await tester.pumpWidget(const SizedBox());
  await rootBundle.loadString('assets/terms.json'); // keep the cache warm
  SharedPreferences.resetStatic();
  await boot(tester, await readyServices(), share: share);
}

/// Phone size in logical pixels with a 1.3× text scale.
void setPhone(WidgetTester tester, Size size, {double textScale = 1.3}) {
  tester.view.physicalSize = size * 3;
  tester.view.devicePixelRatio = 3;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

/// The screen's main vertical list (not the scroller inside a text field).
Finder mainList() => find
    .byElementPredicate(
      (e) =>
          e.widget is Scrollable &&
          (e.widget as Scrollable).axisDirection == AxisDirection.down &&
          e.findAncestorWidgetOfExactType<EditableText>() == null,
    )
    .first;

/// Builds and scrolls to [finder], which may sit lower in a lazy list.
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

Future<void> tapText(WidgetTester tester, String text) =>
    tapFinder(tester, find.text(text));

/// Types into the Detect field and waits for the debounced detection.
Future<void> typePattern(WidgetTester tester, String text) async {
  final field = find.byKey(const Key('pattern-field'));
  await reveal(tester, field);
  await tester.enterText(field, text);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
}

Future<void> back(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pumpAndSettle();
}

bool isEnabled(WidgetTester tester, String key) =>
    tester.widget<ButtonStyleButton>(find.byKey(Key(key))).enabled;

Future<void> scrollToEnd(WidgetTester tester, {Finder? list}) async {
  final l = list ?? mainList();
  for (var i = 0; i < 12; i++) {
    await tester.drag(l, const Offset(0, -1500));
    await tester.pumpAndSettle();
  }
}

final _buttons = find.byWidgetPredicate(
  (w) => w is ButtonStyleButton || w is FloatingActionButton,
);

/// Checks the visible part of the reserved 320 x 50 banner area against every
/// visible button: at least [ContentBanner.gap] apart, with a divider in
/// between. Returns false when no part of the banner is on screen.
bool checkBannerClear(WidgetTester tester, Finder list, Rect viewport) {
  final area = find.byKey(ContentBanner.areaKey);
  if (area.evaluate().isEmpty) return false;
  final full = tester.getRect(area);
  expect(full.size, ContentBanner.size);
  final banner = full.intersect(viewport);
  if (banner.width <= 0 || banner.height <= 0) return false;

  final inList = find
      .descendant(of: list, matching: _buttons)
      .evaluate()
      .toSet();
  final dividerFinder = find.byType(Divider);
  final dividers = [
    for (var i = 0; i < dividerFinder.evaluate().length; i++)
      tester.getRect(dividerFinder.at(i)),
  ];
  final count = _buttons.evaluate().length;
  for (var i = 0; i < count; i++) {
    final e = _buttons.evaluate().elementAt(i);
    var r = tester.getRect(_buttons.at(i));
    if (inList.contains(e)) r = r.intersect(viewport);
    if (r.width <= 0 || r.height <= 0) continue; // scrolled out of view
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

/// Sweeps every scroll position in 10 dp steps, from the end of the list
/// back to the top, and checks the banner against the buttons at each one.
Future<void> expectBannerClearWhileScrolling(
  WidgetTester tester, {
  Finder? list,
}) async {
  expect(_buttons, findsWidgets);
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

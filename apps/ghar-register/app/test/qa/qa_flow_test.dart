// QA (attempt 1): boot, reachability of every spec screen, ad placement per
// session, language switching, reminder default, local-only data.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ghar_register/features/aaj/aaj_screen.dart';
import 'package:ghar_register/features/hisaab/hisaab_card_screen.dart';
import 'package:ghar_register/features/hisaab/hisaab_check_screen.dart';
import 'package:ghar_register/features/month/month_screen.dart';
import 'package:ghar_register/features/onboarding/add_vendors_screen.dart';
import 'package:ghar_register/features/onboarding/language_screen.dart';
import 'package:ghar_register/features/register/day.dart';
import 'package:ghar_register/features/register/models.dart';
import 'package:ghar_register/features/settings/settings_screen.dart';
import 'package:ghar_register/features/vendors/vendors_screen.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../helpers.dart';

void pop(WidgetTester tester) =>
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();

void main() {
  setUp(rootBundle.clear);

  testWidgets('QA: fresh install reaches every spec screen; reminder off; '
      'no ad and no ad request anywhere in the first session', (tester) async {
    final app = await pumpApp(
      tester,
      store: seededStore(lang: null, setupDone: false, vendors: []),
      firstSession: true,
    );
    // 1 Language.
    expect(find.byType(LanguageScreen), findsOneWidget);
    expect(find.byType(ContentBanner), findsNothing);
    await tapKey(tester, 'lang-en');
    await settle(tester);
    // 2 Add vendors.
    expect(find.byType(AddVendorsScreen), findsOneWidget);
    for (final p in ['doodh', 'akhbaar', 'bai']) {
      await tapKey(tester, 'preset-$p');
      await settle(tester);
      await tapKey(tester, 'vendor-save');
      await settle(tester);
    }
    await tapKey(tester, 'vendors-done');
    await settle(tester);
    // 3 Aaj is home, pre-filled: zero taps for a usual day.
    expect(find.byType(AajScreen), findsOneWidget);
    expect(app.store.entries, isEmpty);
    // 4 Away.
    await tapKey(tester, 'away');
    expect(find.byKey(const Key('away-mark')), findsOneWidget);
    pop(tester);
    await tester.pumpAndSettle();
    // 6 Month (tap the vendor row header).
    final firstId = app.store.vendors.keys.first;
    await tester.tap(
      find
          .descendant(
            of: find.byKey(Key('row-$firstId')),
            matching: find.byType(InkWell),
          )
          .first,
    );
    await settle(tester);
    expect(find.byType(MonthScreen), findsOneWidget);
    expect(find.byType(ContentBanner), findsNothing);
    pop(tester);
    await settle(tester);
    // 5 Vendors.
    await tapKey(tester, 'tab-vendors');
    expect(find.byType(VendorsScreen), findsOneWidget);
    // 7 Hisaab check, 8 card.
    await tapKey(tester, 'tab-hisaab');
    await tapKey(tester, 'hisaab-vendor-$firstId');
    expect(find.byType(HisaabCheckScreen), findsOneWidget);
    await tapKey(tester, 'settle');
    await settle(tester);
    expect(find.byType(HisaabCardScreen), findsOneWidget);
    await tapKey(tester, 'card-done');
    // 9 Settings, including the year PDF: made without any ad request.
    await tapKey(tester, 'tab-settings');
    expect(find.byType(SettingsScreen), findsOneWidget);
    expect(
      tester
          .widget<SwitchListTile>(find.byKey(const Key('reminder-toggle')))
          .value,
      isFalse,
    );
    await tester.tap(find.byKey(const Key('year-pdf')));
    await waitFor(
      tester,
      () =>
          app.sharer.paths.isNotEmpty &&
          find.byType(CircularProgressIndicator).evaluate().isEmpty,
    );
    expect(app.pdf.made, 1);

    expect(app.ads.bannersCreated, 0);
    expect(app.ads.rewardedRequests, 0);
    expect(app.ads.interstitialsShown, 0);
    expect(app.reminders.calls, isEmpty, reason: 'notifications off');
    expect(app.store.settings['reminderOn'], isNot('true'));
  });

  testWidgets('QA: returning session: banner only on Aaj and Vendors', (
    tester,
  ) async {
    await pumpApp(tester);
    expect(find.byType(ContentBanner), findsOneWidget, reason: 'Aaj');
    await tapKey(tester, 'tab-vendors');
    expect(find.byType(ContentBanner), findsOneWidget, reason: 'Vendors');
    await tapKey(tester, 'tab-hisaab');
    expect(find.byType(ContentBanner), findsNothing, reason: 'Hisaab list');
    await tapKey(tester, 'hisaab-vendor-1');
    expect(find.byType(ContentBanner), findsNothing, reason: 'Hisaab check');
    await tapKey(tester, 'settle');
    await settle(tester);
    expect(find.byType(ContentBanner), findsNothing, reason: 'card');
    await tapKey(tester, 'card-done');
    await tapKey(tester, 'tab-settings');
    expect(find.byType(ContentBanner), findsNothing, reason: 'Settings');
    await tapKey(tester, 'tab-aaj');
    await tester.tap(find.text('Doodh').first);
    await settle(tester);
    expect(find.byType(MonthScreen), findsOneWidget);
    expect(find.byType(ContentBanner), findsNothing, reason: 'Month');
  });

  testWidgets('QA: language switches both ways from Settings and persists', (
    tester,
  ) async {
    final app = await pumpApp(tester);
    expect(find.text('Settings'), findsWidgets);
    await tapKey(tester, 'tab-settings');
    await tapKey(tester, 'settings-lang-hi');
    await settle(tester);
    expect(app.store.settings['language'], 'hi');
    expect(find.text('Settings'), findsNothing);
    await tapKey(tester, 'tab-aaj');
    expect(find.text('Didn\'t come'), findsNothing);
    expect(find.text('नहीं आया'), findsWidgets);
    await tapKey(tester, 'tab-settings');
    await tapKey(tester, 'settings-lang-en');
    await settle(tester);
    expect(app.store.settings['language'], 'en');
    await tapKey(tester, 'tab-aaj');
    expect(find.text('Didn\'t come'), findsWidgets);
  });

  testWidgets('QA: Hisaab check with a leave on the rate-change day', (
    tester,
  ) async {
    // A rate change and a marked day on the same date must both be listed
    // without a widget error (keys of the explanation rows).
    final store = seededStore();
    store.rates[(1, 20261210)] = const RateChange(
      vendorId: 1,
      from: Day(2026, 12, 10),
      rate: 70,
    );
    store.entries[(1, 20261210)] = const Entry(
      vendorId: 1,
      day: Day(2026, 12, 10),
      mark: DayMark.leave,
    );
    await pumpApp(tester, store: store);
    await tapKey(tester, 'tab-hisaab');
    await tapKey(tester, 'hisaab-vendor-1');
    expect(tester.takeException(), isNull);
    // 9 × 64 + 21 × 70 (10th off) = 576 + 1470.
    expect(find.text('₹ 2,046'), findsOneWidget);
    expect(find.textContaining('10 Dec'), findsNWidgets(2));
  });

  test('QA: no network code of our own, no network packages', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    for (final p in ['http:', 'dio:', 'firebase', 'supabase', 'url_launcher']) {
      expect(pubspec.contains(p), isFalse, reason: p);
    }
    final files = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final f in files) {
      final src = f.readAsStringSync();
      for (final bad in ['HttpClient', 'Socket.', 'package:http/', 'WebView']) {
        expect(src.contains(bad), isFalse, reason: '${f.path}: $bad');
      }
    }
  });
}

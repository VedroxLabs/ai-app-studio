import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ghar_register/features/aaj/aaj_screen.dart';
import 'package:ghar_register/features/hisaab/hisaab_card.dart';
import 'package:ghar_register/features/register/day.dart';
import 'package:ghar_register/features/register/models.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUp(rootBundle.clear);

  group('first run', () {
    testWidgets('English device: language, add vendors, then Aaj is home', (
      tester,
    ) async {
      final app = await pumpApp(
        tester,
        store: seededStore(lang: null, setupDone: false, vendors: []),
        firstSession: true,
      );
      expect(find.byKey(const Key('lang-hi')), findsOneWidget);
      await tapKey(tester, 'lang-en');
      await settle(tester);
      expect(find.text('Add vendors'), findsOneWidget);
      expect(find.byKey(const Key('preset-doodh')), findsOneWidget);
      // 12 presets.
      expect(
        find.byWidgetPredicate(
          (w) =>
              w.key is ValueKey<String> &&
              (w.key! as ValueKey<String>).value.startsWith('preset-'),
        ),
        findsNWidgets(12),
      );
      // Done is disabled until a vendor exists.
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('vendors-done')))
            .onPressed,
        isNull,
      );
      await tapKey(tester, 'preset-doodh');
      await settle(tester);
      await tapKey(tester, 'vendor-save');
      await settle(tester);
      await tapKey(tester, 'preset-bai');
      await settle(tester);
      await tapKey(tester, 'vendor-save');
      await settle(tester);
      await tapKey(tester, 'vendors-done');
      await settle(tester);

      expect(find.byType(AajScreen), findsOneWidget);
      expect(find.text('Doodh (milk)'), findsOneWidget);
      expect(find.text('1 L'), findsOneWidget);
      expect(app.store.vendors, hasLength(2));
      expect(app.store.settings['setupDone'], 'true');
      expect(app.ads.bannersCreated, 0, reason: 'first session');
    });

    testWidgets('Hindi device skips the language picker', (tester) async {
      final app = await pumpApp(
        tester,
        store: seededStore(lang: null, setupDone: false, vendors: []),
        deviceLanguage: 'hi',
        firstSession: true,
      );
      expect(find.byKey(const Key('lang-hi')), findsNothing);
      expect(find.text('वेंडर जोड़ें'), findsOneWidget);
      expect(find.text('दूध'), findsOneWidget);
      expect(app.store.settings['language'], 'hi');
    });
  });

  group('Aaj', () {
    testWidgets('a normal day needs zero taps', (tester) async {
      final app = await pumpApp(tester);
      expect(find.byType(AajScreen), findsOneWidget);
      expect(find.byKey(const Key('value-1')), findsOneWidget);
      expect(find.text('1 L'), findsOneWidget);
      expect(find.text('As usual', skipOffstage: false), findsNWidgets(3));
      expect(app.store.entries, isEmpty);
    });

    testWidgets('−/+, Didn\'t come and Leave are one tap, with undo', (
      tester,
    ) async {
      final app = await pumpApp(tester);
      await tapKey(tester, 'plus-1');
      expect(find.text('1.5 L'), findsOneWidget);
      expect(app.store.entries.values.single.qty, 1.5);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(app.store.entries, isEmpty);
      expect(find.text('1 L'), findsOneWidget);

      await tapKey(tester, 'minus-1');
      expect(find.text('0.5 L'), findsOneWidget);
      await tapKey(tester, 'absent-2');
      expect(
        tester.widget<Text>(find.byKey(const Key('value-2'))).data,
        "Didn't come",
      );
      await tapKey(tester, 'leave-3');
      expect(app.store.entries, hasLength(3));
      // Tapping the active mark again returns to usual.
      await tapKey(tester, 'leave-3');
      expect(app.store.entries, hasLength(2));
    });

    testWidgets('the 7-day strip edits a past day', (tester) async {
      final app = await pumpApp(tester);
      await tapKey(tester, 'strip-2');
      expect(find.text('13 Dec'), findsOneWidget);
      await tapKey(tester, 'absent-1');
      final e = app.store.entries.values.single;
      expect(e.day, const Day(2026, 12, 13));
      expect(e.mark, DayMark.absent);
    });

    testWidgets('Away marks a range for the ticked vendors in one action', (
      tester,
    ) async {
      final app = await pumpApp(tester);
      await tapKey(tester, 'away');
      expect(find.text('Going away'), findsOneWidget);
      await tapKey(tester, 'away-vendor-2'); // Untick the newspaper.
      await tapKey(tester, 'away-mark');
      // 16th–22nd: 7 days × 2 vendors.
      expect(app.store.entries, hasLength(14));
      expect(
        app.store.entries.values.every((e) => e.mark == DayMark.leave),
        isTrue,
      );
      expect(app.store.entries.values.any((e) => e.vendorId == 2), isFalse);
      await tester.tap(find.text('Undo'));
      await tester.pumpAndSettle();
      expect(app.store.entries, isEmpty);
    });

    testWidgets('Hindi numerals show on Aaj', (tester) async {
      await pumpApp(
        tester,
        store: seededStore(lang: 'hi', settings: {'hindiNumerals': 'true'}),
      );
      expect(find.text('१ L'), findsOneWidget);
      expect(find.text('१५ दिसंबर'), findsOneWidget);
    });
  });

  group('Vendors', () {
    testWidgets('rate from date splits the bill', (tester) async {
      final app = await pumpApp(tester);
      await tapKey(tester, 'tab-vendors');
      await tapKey(tester, 'vendor-menu-1');
      await tapKey(tester, 'menu-rate');
      await tester.enterText(find.byKey(const Key('rate-field')), '70');
      await tapKey(tester, 'rate-save');
      expect(
        app.store.rates.values.where((r) => r.vendorId == 1),
        hasLength(2),
      );
      expect(find.textContaining('₹ 70'), findsOneWidget);
    });

    testWidgets('delete a vendor', (tester) async {
      final app = await pumpApp(tester);
      await tapKey(tester, 'tab-vendors');
      await tapKey(tester, 'vendor-menu-2');
      await tapKey(tester, 'menu-delete');
      await tapKey(tester, 'confirm-delete');
      expect(app.store.vendors.keys, [1, 3]);
    });

    testWidgets('the vendor form has only the allowed fields (GR-3)', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapKey(tester, 'tab-vendors');
      await tapKey(tester, 'add-vendor');
      await tapKey(tester, 'preset-bai');
      final keys = tester
          .widgetList<TextFormField>(
            find.byType(TextFormField, skipOffstage: false),
          )
          .map((w) => (w.key! as ValueKey<String>).value)
          .toSet();
      expect(keys, {'field-name', 'field-rate', 'field-free', 'field-note'});
      await tapKey(tester, 'shape-quantity');
      final qtyKeys = tester
          .widgetList<TextFormField>(
            find.byType(TextFormField, skipOffstage: false),
          )
          .map((w) => (w.key! as ValueKey<String>).value)
          .toSet();
      expect(qtyKeys, {
        'field-name',
        'field-usual',
        'field-unit',
        'field-rate',
        'field-note',
      });
    });
  });

  group('Hisaab check and card', () {
    testWidgets('shows the difference and the days that explain it', (
      tester,
    ) async {
      final store = seededStore();
      for (final d in [5, 6]) {
        store.entries[(1, Day(2026, 12, d).key)] = Entry(
          vendorId: 1,
          day: Day(2026, 12, d),
          mark: DayMark.absent,
        );
      }
      await pumpApp(tester, store: store);
      await tapKey(tester, 'tab-hisaab');
      expect(find.text('December 2026'), findsOneWidget);
      await tapKey(tester, 'hisaab-vendor-1');
      expect(find.text('₹ 1,856'), findsOneWidget); // 29 × 64
      expect(find.byKey(const Key('explain-5')), findsOneWidget);
      expect(find.byKey(const Key('explain-6')), findsOneWidget);
      await tester.enterText(find.byKey(const Key('asked-field')), '1984');
      await tester.pumpAndSettle();
      expect(
        tester.widget<Text>(find.byKey(const Key('difference'))).data,
        '+₹ 128',
      );
      expect(find.byKey(const Key('hint-all-usual')), findsOneWidget);
    });

    testWidgets('settle, share the card through the chooser, file removed', (
      tester,
    ) async {
      final app = await pumpApp(tester);
      await tapKey(tester, 'tab-hisaab');
      await tapKey(tester, 'hisaab-vendor-1');
      await tester.enterText(find.byKey(const Key('asked-field')), '1984');
      await tapKey(tester, 'settle');
      await settle(tester);
      expect(find.byType(HisaabCard), findsOneWidget);
      expect(app.store.settlements.values.single.asked, 1984);

      await tapKey(tester, 'paid-toggle');
      expect(app.store.settlements.values.single.paid, isTrue);

      await tester.tap(find.byKey(const Key('share-card')));
      await waitFor(
        tester,
        () =>
            app.sharer.paths.isNotEmpty &&
            tester
                    .widget<FilledButton>(find.byKey(const Key('share-card')))
                    .onPressed !=
                null,
      );
      expect(app.sharer.paths, hasLength(1));
      expect(app.sharer.mimeTypes.single, 'image/png');
      expect(app.sharer.sizes.single, greaterThan(1000));
      expect(File(app.sharer.paths.single).existsSync(), isFalse);

      await tapKey(tester, 'card-done');
      expect(find.byKey(const Key('streak')), findsOneWidget);
      expect(find.text('Months settled in a row: 1'), findsOneWidget);
      expect(find.text('Settled'), findsOneWidget);
      expect(app.ads.interstitialsShown, 0);
    });

    testWidgets('the card renders Hindi with Hindi numerals', (tester) async {
      final store = seededStore(
        lang: 'hi',
        settings: {'hindiNumerals': 'true', 'householdName': 'Sharma ghar'},
      );
      await pumpApp(tester, store: store);
      await tapKey(tester, 'tab-hisaab');
      await tapKey(tester, 'hisaab-vendor-1');
      await tapKey(tester, 'settle');
      await settle(tester);
      final card = tester.widget<HisaabCard>(find.byType(HisaabCard));
      expect(card.data.title, 'दूध · Doodh');
      expect(card.data.subtitle, startsWith('Sharma ghar'));
      expect(card.data.fmt.rupees(card.data.register), '₹ १,९८४');
      expect(
        card.data.fmt.monthBoth(card.data.month),
        'दिसंबर २०२६ · December २०२६',
      );
      expect(find.text('₹ १,९८४'), findsNothing); // Drawn, not a Text widget.
    });
  });
}

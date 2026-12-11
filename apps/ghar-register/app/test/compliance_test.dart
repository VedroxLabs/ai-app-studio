import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ghar_register/app/app_config.dart';
import 'package:ghar_register/app/strings.dart';
import 'package:studio_core/studio_core.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

/// AC7 scope guard: words the UI and presets must never use.
final forbidden = RegExp(
  r'\b(salary|khata|wallet|upi|payment app|loan|emi|udhaar)\b|वेतन|ख़ाता|खाता|लोन|उधार|वॉलेट',
  caseSensitive: false,
);

void main() {
  setUp(rootBundle.clear);

  group('AC7 scope guard', () {
    test('no forbidden word in any string, preset or notification', () {
      final sources = <String, String>{
        for (final f in ['lib/l10n/app_en.arb', 'lib/l10n/app_hi.arb'])
          f: File(f).readAsStringSync(),
        'assets/presets.json': File('assets/presets.json').readAsStringSync(),
        'reminder':
            '${ReminderText.title} ${ReminderText.body} ${ReminderText.channel}',
      };
      for (final e in sources.entries) {
        final values = e.key.endsWith('.arb')
            ? (jsonDecode(e.value) as Map<String, dynamic>).values
                  .whereType<String>()
                  .join('\n')
            : e.value;
        expect(forbidden.hasMatch(values), isFalse, reason: e.key);
      }
    });

    test('Hindi and English have the same keys', () {
      Map<String, dynamic> read(String f) =>
          jsonDecode(File(f).readAsStringSync()) as Map<String, dynamic>;
      final en = read('lib/l10n/app_en.arb').keys
          .where((k) => !k.startsWith('@'));
      final hi = read('lib/l10n/app_hi.arb').keys
          .where((k) => !k.startsWith('@'));
      expect(hi.toSet(), en.toSet());
    });

    test('12 bilingual presets', () {
      final p =
          (jsonDecode(File('assets/presets.json').readAsStringSync())
                  as Map<String, dynamic>)['presets']
              as List;
      expect(p, hasLength(12));
      for (final x in p.cast<Map<String, dynamic>>()) {
        expect(x['hi'], isNotEmpty);
        expect(x['en'], isNotEmpty);
        expect(File('assets/glyphs/${x['key']}.png').existsSync(), isTrue);
      }
    });

    test('no dues, balance or payment code', () {
      final src = Directory('lib')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.endsWith('.dart') && !f.path.contains('/l10n/'))
          .map((f) => f.readAsStringSync().toLowerCase())
          .join('\n');
      for (final w in [
        'upi:',
        'upi://',
        'balance',
        'outstanding',
        'advance',
        'url_launcher',
      ]) {
        expect(src.contains(w), isFalse, reason: w);
      }
    });
  });

  group('AC8 permissions (GR-1)', () {
    final manifest = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    final perms =
        RegExp(
              r'<uses-permission android:name="android\.permission\.(\w+)"(\s+tools:node="remove")?',
            )
            .allMatches(manifest)
            .map((m) => '${m.group(1)}${m.group(2) == null ? '' : ' remove'}')
            .toList();

    test('only POST_NOTIFICATIONS and RECEIVE_BOOT_COMPLETED are added', () {
      expect(perms, [
        'POST_NOTIFICATIONS',
        'RECEIVE_BOOT_COMPLETED',
        'VIBRATE remove',
      ]);
      for (final bad in [
        'SCHEDULE_EXACT_ALARM',
        'USE_EXACT_ALARM',
        'READ_EXTERNAL_STORAGE',
        'WRITE_EXTERNAL_STORAGE',
        'READ_CONTACTS',
        'READ_SMS',
        'CAMERA',
        'ACCESS_FINE_LOCATION',
        'QUERY_ALL_PACKAGES',
      ]) {
        expect(manifest.contains(bad), isFalse, reason: bad);
      }
    });

    test('the reminder schedule is inexact', () {
      final src = File('lib/features/platform/reminders.dart')
          .readAsStringSync();
      expect(src, contains('AndroidScheduleMode.inexactAllowWhileIdle'));
      expect(src.contains('AndroidScheduleMode.exact'), isFalse);
      expect(src.contains('alarmClock'), isFalse);
    });
  });

  group('GR-9 reminder', () {
    test('notification text has no names or amounts', () {
      for (final t in [ReminderText.title, ReminderText.body]) {
        expect(RegExp(r'[0-9०-९₹]').hasMatch(t), isFalse);
      }
      expect(ReminderText.title, 'आज का रजिस्टर');
      expect(ReminderText.body, 'Aaj ka register');
    });

    testWidgets('off by default; permission only from the toggle, after '
        'the explanation', (tester) async {
      final app = await pumpApp(tester);
      expect(app.reminders.calls, isEmpty, reason: 'nothing on start');
      await tapKey(tester, 'tab-settings');
      final toggle = tester.widget<SwitchListTile>(
        find.byKey(const Key('reminder-toggle')),
      );
      expect(toggle.value, isFalse);
      await tapKey(tester, 'reminder-toggle');
      expect(find.byKey(const Key('reminder-explain')), findsOneWidget);
      expect(find.textContaining('आज का रजिस्टर'), findsOneWidget);
      expect(find.textContaining('Aaj ka register'), findsOneWidget);
      expect(app.reminders.calls, isEmpty, reason: 'not before Continue');
      await tapKey(tester, 'reminder-continue');
      expect(app.reminders.calls, ['request', 'schedule 8:0']);
      expect(app.store.settings['reminderOn'], 'true');
      await tapKey(tester, 'reminder-toggle');
      expect(app.reminders.calls.last, 'cancel');
      expect(app.store.settings['reminderOn'], 'false');
    });

    testWidgets('denied permission leaves the reminder off', (tester) async {
      final app = await pumpApp(tester);
      app.reminders.grant = false;
      await tapKey(tester, 'tab-settings');
      await tapKey(tester, 'reminder-toggle');
      await tapKey(tester, 'reminder-continue');
      expect(app.reminders.calls, ['request']);
      expect(app.store.settings['reminderOn'], isNot('true'));
    });
  });

  group('AC12 copy (GR-8)', () {
    test('no "never leaves your phone" claim', () {
      for (final f in ['lib/l10n/app_en.arb', 'lib/l10n/app_hi.arb']) {
        final s = File(f).readAsStringSync().toLowerCase();
        expect(s.contains('never leaves'), isFalse);
        expect(s.contains('leaves your phone'), isFalse);
      }
    });

    testWidgets('settings shows the approved privacy line', (tester) async {
      await pumpApp(tester);
      await tapKey(tester, 'tab-settings');
      await tester.scrollUntilVisible(
        find.byKey(const Key('credits')),
        200,
        scrollable: find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .last,
      );
      expect(
        find.text('No account, no login. We never receive your register.'),
        findsOneWidget,
      );
      expect(find.text('Privacy policy'), findsOneWidget);
      expect(find.text('Open-source licences'), findsOneWidget);
    });
  });

  group('G ad rating and Hindi settings tiles', () {
    test('production services request G-rated ads only', () {
      expect(AppConfig.maxAdContentRating, AdContentRating.g);
      final main = File('lib/main.dart').readAsStringSync();
      expect(
        main,
        contains('maxAdContentRating: AppConfig.maxAdContentRating'),
      );
    });

    testWidgets('Hindi locale shows Hindi settings tiles', (tester) async {
      await pumpApp(tester, store: seededStore(lang: 'hi'));
      await tapKey(tester, 'tab-settings');
      await tester.scrollUntilVisible(
        find.text(StudioSettingsLabels.hindi.licences),
        200,
        scrollable: find
            .byWidgetPredicate(
              (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
            )
            .last,
      );
      expect(find.text(StudioSettingsLabels.hindi.licences), findsOneWidget);
      expect(find.text('Open-source licences'), findsNothing);
    });

    test('Hindi credits names the Hindi licences tile', () {
      final hi =
          (jsonDecode(File('lib/l10n/app_hi.arb').readAsStringSync())
                  as Map<String, dynamic>)['creditsBody']
              as String;
      expect(hi, contains(StudioSettingsLabels.hindi.licences));
      expect(hi.contains('Open-source licences'), isFalse);
    });
  });

  group('credits (legal D1)', () {
    test('both languages credit Material Icons, none claims all icons', () {
      for (final f in ['lib/l10n/app_en.arb', 'lib/l10n/app_hi.arb']) {
        final body =
            (jsonDecode(File(f).readAsStringSync())
                    as Map<String, dynamic>)['creditsBody']
                as String;
        expect(body, contains('Material Icons'), reason: f);
        expect(body, contains('Google'), reason: f);
        expect(body, contains('CC BY 4.0'), reason: f);
        expect(body, contains('Noto Sans Devanagari'), reason: f);
        expect(body.contains('Icons and drawings: original'), isFalse);
        expect(body.contains('आइकन और चित्र: स्टूडियो का अपना काम'), isFalse);
      }
    });

    testWidgets('Settings → Credits shows the Material Icons credit', (
      tester,
    ) async {
      await pumpApp(tester);
      await tapKey(tester, 'tab-settings');
      await tapKey(tester, 'credits');
      expect(
        find.textContaining('Material Icons by Google (CC BY 4.0)'),
        findsOneWidget,
      );
    });
  });

  group('deletion', () {
    testWidgets('delete everything returns to vendor setup', (tester) async {
      final app = await pumpApp(tester);
      await tapKey(tester, 'tab-settings');
      await tapKey(tester, 'delete-all');
      await tapKey(tester, 'confirm-delete-all');
      await settle(tester);
      expect(app.store.vendors, isEmpty);
      expect(find.byKey(const Key('preset-doodh')), findsOneWidget);
    });
  });
}

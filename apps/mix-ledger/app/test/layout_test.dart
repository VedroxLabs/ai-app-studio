// AC12: portrait lock; 320 × 640 dp at 1.3× text with no overflow on any
// screen; tap targets ≥ 48 dp; edge-to-edge insets; disposal line on Detail.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mix_ledger/app/orientation.dart';
import 'package:mix_ledger/app/strings.dart';
import 'package:mix_ledger/features/engine/batch.dart';
import 'package:mix_ledger/features/engine/rules.dart';

import 'support/harness.dart';

/// A long-labelled batch with everything the cards can show.
List<Batch> fullLedger() {
  final dev = Batch(
    id: 1,
    type: BathType.developer,
    label: 'W' * 40,
    mixed: DateTime(2026, 10, 1),
    volumeMl: 20000,
    capacityCenti: 100000,
    shelfDays: 3650,
    baseSec: 3600,
    rule: const ReuseRule.replenish(z: 500),
    tempNote: 'T' * 200,
  );
  for (var i = 0; i < 5; i++) {
    dev.runs.add(
      RunEntry(
        at: DateTime(2026, 11, i + 1),
        lines: const [
          RunLine(label: '135-36', eqCenti: 100, count: 99),
          RunLine(label: '4×5 sheet', eqCenti: 25, count: 99),
          RunLine(label: '8×10 sheet', eqCenti: 100, count: 99),
        ],
        equivCenti: 22275,
        timeSec: 3600,
        replenishCentiMl: 500 * 22275,
        note: 'N' * 200,
      ),
    );
  }
  final fix = Batch(
    id: 2,
    type: BathType.blix,
    label: 'M' * 40,
    mixed: DateTime(2026, 11, 1),
  );
  fix.clips.addAll([
    ClipTest(at: DateTime(2026, 11, 2), clearTenths: 300, multiplierTenths: 25),
    ClipTest(
      at: DateTime(2026, 11, 3),
      clearTenths: 5999,
      multiplierTenths: 30,
    ),
  ]);
  return [dev, fix];
}

Future<void> expectClean(WidgetTester tester, String where) async {
  expect(tester.takeException(), isNull, reason: 'overflow on $where');
  await expectLater(
    tester,
    meetsGuideline(androidTapTargetGuideline),
    reason: 'tap targets on $where',
  );
}

/// Scrolls the screen's list from top to end, checking for overflow.
Future<void> sweep(WidgetTester tester, String where) async {
  tester.state<ScrollableState>(mainList()).position.jumpTo(0);
  await tester.pumpAndSettle();
  await expectClean(tester, where);
  for (var i = 0; i < 30; i++) {
    await tester.drag(mainList(), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull, reason: 'overflow on $where');
  }
}

void main() {
  setUp(() {
    resetStorage();
    rootBundle.clear();
  });

  group('portrait lock', () {
    testWidgets('lockPortrait asks the platform for portrait only', (
      tester,
    ) async {
      final calls = <MethodCall>[];
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          calls.add(call);
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );
      await lockPortrait();
      final call = calls.singleWhere(
        (c) => c.method == 'SystemChrome.setPreferredOrientations',
      );
      expect(call.arguments, ['DeviceOrientation.portraitUp']);
    });

    test('main() locks portrait before runApp; manifest too', () {
      final main = File('lib/main.dart').readAsStringSync();
      final lock = main.indexOf('await lockPortrait();');
      expect(lock, greaterThan(0));
      expect(lock, lessThan(main.indexOf('runApp(')));
      expect(
        File('android/app/src/main/AndroidManifest.xml').readAsStringSync(),
        contains('android:screenOrientation="portrait"'),
      );
    });
  });

  testWidgets('320 × 640 at 1.3×: every screen fits, targets ≥ 48 dp', (
    tester,
  ) async {
    setPhone(tester, const Size(320, 640));
    final semantics = tester.ensureSemantics();
    seedLedger(fullLedger());
    await boot(tester, null, FakeReminderScheduler());
    await sweep(tester, 'Batches');

    await openBatch(tester, 1);
    await reveal(tester, find.text(Strings.disposalLine));
    expect(find.text(Strings.disposalLine), findsOneWidget);
    await sweep(tester, 'Detail (developer)');
    await tapKey(tester, 'log-run');
    for (var i = 0; i < 12; i++) {
      await tester.tap(find.byKey(const Key('inc-4x5')));
    }
    await tester.pumpAndSettle();
    await expectClean(tester, 'Log a run');
    await closeSheet(tester);
    await tapKey(tester, 'edit-batch');
    await sweep(tester, 'Editor');
    await back(tester);
    await back(tester);

    await openBatch(tester, 2);
    await sweep(tester, 'Detail (blix)');
    await tapKey(tester, 'clip-test');
    await enter(tester, 'clip-typed', '599.9');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await sweep(tester, 'Clip test');
    await back(tester);
    await back(tester);

    await tapKey(tester, 'mix-batch');
    await tapKey(tester, 'save-batch'); // all inline errors showing
    await tapKey(tester, 'rule-percentPerRoll');
    await sweep(tester, 'New batch with errors');
    await back(tester);

    await openMenu(tester, 'calculator');
    await enter(tester, 'calc-n', '1000');
    await enter(tester, 'calc-volume', '20000');
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    await sweep(tester, 'Calculator');
    await back(tester);

    await openMenu(tester, 'settings');
    await sweep(tester, 'Settings');
    semantics.dispose();
  });

  testWidgets('empty state fits at 320 × 640, 1.3×', (tester) async {
    setPhone(tester, const Size(320, 640));
    await boot(tester);
    expect(tester.takeException(), isNull);
    expect(find.text(Strings.emptyTitle), findsOneWidget);
  });

  testWidgets('edge-to-edge: the pinned button clears the gesture bar', (
    tester,
  ) async {
    setPhone(tester, const Size(320, 640));
    tester.view.padding = const FakeViewPadding(top: 72, bottom: 72);
    await boot(tester);
    final button = tester.getRect(find.byKey(const Key('mix-batch')));
    expect(button.bottom, lessThanOrEqualTo(640 - 24));
    final appBar = tester.getRect(find.byType(AppBar));
    expect(appBar.top, 0);
    expect(
      tester.getRect(find.text('Mix Ledger')).top,
      greaterThanOrEqualTo(24),
    );
  });
}

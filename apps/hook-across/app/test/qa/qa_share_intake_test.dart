// QA (attempt 1): share intake on the cold and warm paths, and the ad rules
// around it.
//
// D5: a share arriving while Result is open pops Result. That pop must not
// count as "leaving Result": an interstitial would then appear the moment
// the user arrives from another app, which is an app-entry interstitial,
// not a natural break.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_across/app/strings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../support/harness.dart';

Future<void> convertOnce(WidgetTester tester, String text) async {
  await tapKey(tester, 'paste-pattern');
  await typePattern(tester, text);
  await tapKey(tester, 'convert');
  expect(find.byKey(const Key('summary')), findsOneWidget);
}

String fieldText(WidgetTester tester) => tester
    .widget<TextField>(find.byKey(const Key('pattern-field')))
    .controller!
    .text;

void main() {
  setUp(() {
    resetPrefs();
    rootBundle.clear();
  });

  testWidgets('cold start, first session: Detect prefilled, no ad anywhere', (
    tester,
  ) async {
    final services = await readyServices(firstSession: true);
    final share = FakeShareChannel(pending: 'Row 1: 2 sc, skip 1');
    await boot(tester, services, share: share);
    expect(find.text(Strings.detectTitle), findsOneWidget);
    expect(fieldText(tester), 'Row 1: 2 sc, skip 1');
    await tapKey(tester, 'convert');
    await back(tester);
    await back(tester);
    expect(find.byKey(ContentBanner.areaKey), findsOneWidget);
    expect(tester.getSize(find.byKey(ContentBanner.areaKey)).height, 0);
    expect(adsOf(services).bannersCreated, 0);
    expect(adsOf(services).interstitialsShown, 0);
  });

  testWidgets('cold start with over 50,000 characters: inline error, no '
      'truncation, no crash', (tester) async {
    final big = '2 htr, miss 1. ' * 3400; // 51,000 characters
    await boot(
      tester,
      await readyServices(),
      share: FakeShareChannel(pending: big),
    );
    expect(fieldText(tester).length, big.length);
    expect(find.text(Strings.errTooLong), findsOneWidget);
    expect(isEnabled(tester, 'convert'), isFalse);
    expect(tester.takeException(), isNull);
  });

  testWidgets('cold start with whitespace only: empty state, Convert off', (
    tester,
  ) async {
    await boot(
      tester,
      await readyServices(),
      share: FakeShareChannel(pending: '  \n\t '),
    );
    expect(find.text(Strings.detectTitle), findsOneWidget);
    expect(isEnabled(tester, 'convert'), isFalse);
  });

  testWidgets('warm: a share over an open dialog lands on a fresh Detect', (
    tester,
  ) async {
    final share = FakeShareChannel();
    await boot(tester, await readyServices(), share: share);
    await convertOnce(tester, '2 tr, miss 1');
    await tapKey(tester, 'save'); // title dialog open
    expect(find.byKey(const Key('title-field')), findsOneWidget);
    share.shareIn('sc in each st, skip 1');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('title-field')), findsNothing);
    expect(fieldText(tester), 'sc in each st, skip 1');
    await back(tester);
    expect(find.text(Strings.emptyTitle), findsOneWidget, reason: 'one Detect');
    expect(tester.takeException(), isNull);
  });

  testWidgets('warm: two quick shares open one Detect with the latest text', (
    tester,
  ) async {
    final share = FakeShareChannel();
    await boot(tester, await readyServices(), share: share);
    share.shareIn('first: htr');
    share.shareIn('second: sc');
    await tester.pumpAndSettle();
    expect(fieldText(tester), 'second: sc');
    await back(tester);
    expect(find.text(Strings.emptyTitle), findsOneWidget);
  });

  testWidgets('D5: a share that pops Result does not show an interstitial', (
    tester,
  ) async {
    final services = await readyServices();
    final share = FakeShareChannel();
    await boot(tester, services, share: share);
    await convertOnce(tester, '2 tr, miss 1');
    await back(tester);
    await back(tester);
    await convertOnce(tester, '3 htr, miss 2'); // 2nd conversion, on Result
    expect(adsOf(services).interstitialsShown, 0);

    share.shareIn('sc in each st, skip 1');
    await tester.pumpAndSettle();
    expect(find.text(Strings.detectTitle), findsOneWidget);
    expect(
      adsOf(services).interstitialsShown,
      0,
      reason: 'interstitial fired on arrival from another app',
    );
  });
}

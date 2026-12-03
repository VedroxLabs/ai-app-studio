import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_across/app/strings.dart';
import 'package:hook_across/features/engine/engine.dart';
import 'package:hook_across/features/result/diff_text.dart';
import 'package:hook_across/features/storage/saved_pattern.dart';
import 'package:material_ui/material_ui.dart';

import 'support/fixtures.dart';
import 'support/harness.dart';
import 'support/table.dart';

/// The three phones from the spec and the builder brief, all at 1.3× text.
const phones = {
  '320x568': Size(320, 568),
  '320x640': Size(320, 640),
  '411x891': Size(411, 891),
};

Future<String> verdictTitle(WidgetTester tester) async {
  await reveal(tester, find.byKey(const Key('verdict-title')));
  return tester.widget<Text>(find.byKey(const Key('verdict-title'))).data!;
}

String summary(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('summary'))).data!;

void main() {
  setUp(() {
    resetPrefs();
    rootBundle.clear();
  });

  testWidgets('boots to Patterns with the empty state and example', (
    tester,
  ) async {
    await boot(tester, await readyServices());
    expect(find.text(Strings.emptyTitle), findsOneWidget);
    expect(find.text(Strings.tryExample), findsOneWidget);
    expect(find.text(Strings.pastePattern), findsOneWidget);
    expect(find.byTooltip(Strings.glossaryTitle), findsOneWidget);
    expect(find.byTooltip(Strings.settingsTitle), findsOneWidget);
  });

  for (final phone in phones.entries) {
    testWidgets('core loop at ${phone.key}, 1.3× text: example → detect → '
        'convert → diff → save → reopen', (tester) async {
      setPhone(tester, phone.value);
      await boot(tester, await readyServices());

      // Detect: the bundled UK sample.
      await tapKey(tester, 'try-example');
      expect(find.text(Strings.detectTitle), findsOneWidget);
      expect(await verdictTitle(tester), 'Looks UK');
      expect(find.text('htr ×6'), findsOneWidget);
      expect(find.text('miss ×3'), findsOneWidget);
      expect(isEnabled(tester, 'convert'), isTrue);
      expect(find.text(Strings.convertTo(Dialect.us)), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Result.
      await tapKey(tester, 'convert');
      final conversion = engine.convert(examplePattern(), Dialect.uk);
      expect(
        summary(tester),
        Strings.summary(conversion.changedCount, conversion.ambiguousCount),
      );
      expect(find.text(Strings.direction(Dialect.uk)), findsOneWidget);
      expect(tester.takeException(), isNull);

      // Tap a tinted term: original and rule.
      await reveal(tester, find.byType(DiffLine).at(1));
      final firstChange = conversion.changes.first;
      await tester.tapOnText(
        find.textRange.ofSubstring(firstChange.replacement),
      );
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('sheet-original')), findsOneWidget);
      expect(
        tester.widget<Text>(find.byKey(const Key('sheet-original'))).data,
        firstChange.original,
      );
      expect(
        tester.widget<Text>(find.byKey(const Key('sheet-rule'))).data,
        Strings.rule(firstChange, Dialect.uk),
      );
      expect(tester.takeException(), isNull);
      Navigator.of(tester.element(find.byKey(const Key('sheet-rule')))).pop();
      await tester.pumpAndSettle();

      // Changes sheet: one row per change, each ≥ 48 dp.
      await tester.tap(find.byKey(const Key('changes')));
      await tester.pumpAndSettle();
      final rows = find.byKey(const Key('change-row-0'));
      expect(rows, findsOneWidget);
      expect(tester.getSize(rows).height, greaterThanOrEqualTo(48));
      final list = find.byKey(const Key('changes-list'));
      await tester.scrollUntilVisible(
        find.byKey(Key('change-row-${conversion.changes.length - 1}')),
        100,
        scrollable: find.descendant(
          of: list,
          matching: find.byType(Scrollable),
        ),
      );
      expect(
        find.byKey(Key('change-row-${conversion.changes.length}')),
        findsNothing,
      );
      expect(tester.takeException(), isNull);
      Navigator.of(tester.element(list)).pop();
      await tester.pumpAndSettle();

      // Show original.
      await tapKey(tester, 'show-original');
      await reveal(tester, find.textContaining('Hook: 4 mm.'));
      expect(find.textContaining('Hook: 4 mm.'), findsOneWidget);
      await tapKey(tester, 'show-original');

      // Save with the default title.
      await tapKey(tester, 'save');
      expect(find.byKey(const Key('title-field')), findsOneWidget);
      expect(find.text('Lilac Ripple Coaster'), findsWidgets);
      await tapKey(tester, 'title-save');
      expect(find.text(Strings.saved), findsOneWidget);
      expect(tester.takeException(), isNull);

      await back(tester); // Result → Detect
      await back(tester); // Detect → Patterns
      expect(find.text('Lilac Ripple Coaster'), findsOneWidget);
      expect(find.text('UK → US'), findsOneWidget);

      await tapText(tester, 'Lilac Ripple Coaster');
      expect(
        summary(tester),
        Strings.summary(conversion.changedCount, conversion.ambiguousCount),
      );
      expect(find.text(Strings.saved), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('every other screen fits at ${phone.key}, 1.3× text', (
      tester,
    ) async {
      setPhone(tester, phone.value);
      await boot(tester, await readyServices());
      await tester.tap(find.byTooltip(Strings.glossaryTitle));
      await tester.pumpAndSettle();
      await tapKey(tester, 'filter-hooks');
      await scrollToEnd(
        tester,
        list: find
            .descendant(
              of: find.byKey(const Key('glossary-list')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(tester.takeException(), isNull);
      await back(tester);
      await tester.tap(find.byTooltip(Strings.settingsTitle));
      await tester.pumpAndSettle();
      await tapText(tester, Strings.credits);
      expect(tester.takeException(), isNull);
      await tapText(tester, Strings.close);
      await back(tester);
      await tapKey(tester, 'paste-pattern');
      await typePattern(tester, 'sc 2, htr 2');
      expect(await verdictTitle(tester), 'Mixed');
      await typePattern(tester, 'x' * 50001);
      expect(find.text(Strings.errTooLong), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets("AC1: Can't tell keeps Convert disabled until US or UK", (
    tester,
  ) async {
    await boot(tester, await readyServices());
    await tapKey(tester, 'paste-pattern');
    await typePattern(tester, 'ch 4, 12 dc in ring, ss to join');
    expect(await verdictTitle(tester), "Can't tell");
    expect(
      tester.widget<Text>(find.byKey(const Key('verdict-evidence'))).data,
      'Only shared terms found (dc ×1, ch ×1, ss ×1)',
    );
    expect(find.text(Strings.chooseDialect), findsOneWidget);
    expect(isEnabled(tester, 'convert'), isFalse);

    await tapKey(tester, 'pick-us');
    expect(find.byType(AlertDialog), findsNothing); // nothing to argue with
    expect(isEnabled(tester, 'convert'), isTrue);
    await tapKey(tester, 'convert');
    expect(summary(tester), Strings.summary(1, 0)); // dc → tr
  });

  testWidgets('AC1: Mixed has nothing preselected', (tester) async {
    await boot(tester, await readyServices());
    await tapKey(tester, 'paste-pattern');
    await typePattern(tester, 'sc 2, htr 2');
    expect(await verdictTitle(tester), 'Mixed');
    final seg = tester.widget<SegmentedButton<Dialect>>(
      find.byKey(const Key('written-in')),
    );
    expect(seg.selected, isEmpty);
    expect(isEnabled(tester, 'convert'), isFalse);
    await tapKey(tester, 'pick-uk');
    expect(isEnabled(tester, 'convert'), isTrue);
  });

  testWidgets('AC1: Mostly US lists htr as a conflict', (tester) async {
    await boot(tester, await readyServices());
    await tapKey(tester, 'paste-pattern');
    await typePattern(tester, 'sc, sc, sc, sc, htr');
    expect(await verdictTitle(tester), 'Mostly US');
    expect(find.text('sc ×4'), findsOneWidget);
    expect(
      tester.widget<Text>(find.byKey(const Key('verdict-conflicts'))).data,
      'Conflicts: htr ×1',
    );
    expect(isEnabled(tester, 'convert'), isTrue);
  });

  testWidgets('picking against the verdict asks first', (tester) async {
    await boot(tester, await readyServices());
    await tapKey(tester, 'try-example');
    await tapKey(tester, 'pick-us');
    expect(find.text(Strings.confirmTitle(Dialect.us)), findsOneWidget);
    await tapText(tester, Strings.cancel);
    expect(find.text(Strings.convertTo(Dialect.us)), findsOneWidget);

    await tapKey(tester, 'pick-us');
    await tapKey(tester, 'confirm-against');
    expect(find.text(Strings.convertTo(Dialect.uk)), findsOneWidget);
  });

  testWidgets('empty or whitespace input disables Convert', (tester) async {
    await boot(tester, await readyServices());
    await tapKey(tester, 'paste-pattern');
    expect(isEnabled(tester, 'convert'), isFalse);
    expect(find.text(Strings.emptyInput), findsOneWidget);
    await typePattern(tester, '   \n  ');
    expect(isEnabled(tester, 'convert'), isFalse);
  });

  testWidgets('AC7: input over 50,000 characters: inline error, no '
      'truncation, Convert disabled', (tester) async {
    await boot(tester, await readyServices());
    await tapKey(tester, 'paste-pattern');
    final long = 'dc ' * 16667; // 50,001 characters
    expect(long.length, 50001);
    await typePattern(tester, long);
    expect(find.text(Strings.errTooLong), findsOneWidget);
    expect(isEnabled(tester, 'convert'), isFalse);
    final field = tester.widget<TextField>(
      find.byKey(const Key('pattern-field')),
    );
    expect(field.controller!.text.length, 50001);

    // Exactly 50,000 is accepted (and runs in a background isolate).
    await tester.runAsync(() async {
      await tester.enterText(
        find.byKey(const Key('pattern-field')),
        long.substring(0, 50000),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });
    await tester.pumpAndSettle();
    expect(find.text(Strings.errTooLong), findsNothing);
    expect(await verdictTitle(tester), "Can't tell");
  });

  testWidgets('AC5: summary count equals the number of changes', (
    tester,
  ) async {
    await boot(tester, await readyServices());
    await tapKey(tester, 'paste-pattern');
    await typePattern(tester, '2 tr, miss 1, 4-ply, DK, H-8 hook. tension');
    await tapKey(tester, 'convert');
    final c = engine.convert(
      '2 tr, miss 1, 4-ply, DK, H-8 hook. tension',
      Dialect.uk,
    );
    expect(c.changedCount, 4);
    expect(c.ambiguousCount, 1);
    expect(summary(tester), '4 terms changed, 1 ambiguous');

    // Ambiguous term: tapping shows the note, text unchanged.
    await tester.tapOnText(find.textRange.ofSubstring('4-ply'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('sheet-rule'))).data,
      c.changes.firstWhere((x) => x.isAmbiguous).note,
    );
    Navigator.of(tester.element(find.byKey(const Key('sheet-rule')))).pop();
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('changes')));
    await tester.pumpAndSettle();
    for (var i = 0; i < c.changes.length; i++) {
      final row = find.byKey(Key('change-row-$i'));
      expect(row, findsOneWidget);
      expect(tester.getSize(row).height, greaterThanOrEqualTo(48));
    }
  });

  testWidgets('diff spans are tinted and underlined', (tester) async {
    await boot(tester, await readyServices());
    await tapKey(tester, 'paste-pattern');
    await typePattern(tester, '2 tr, 4-ply');
    await tapKey(tester, 'pick-uk'); // only shared terms: Can't tell
    await tapKey(tester, 'convert');
    final rich = tester
        .widgetList<RichText>(
          find.descendant(
            of: find.byType(DiffLine),
            matching: find.byType(RichText),
          ),
        )
        .first;
    final styled = <TextSpan>[];
    rich.text.visitChildren((s) {
      if (s is TextSpan && s.recognizer != null) styled.add(s);
      return true;
    });
    expect(styled.map((s) => s.text), ['dc', '4-ply']);
    for (final s in styled) {
      expect(s.style!.decoration, TextDecoration.underline);
      expect(s.style!.backgroundColor, isNotNull);
    }
    expect(styled[0].style!.decorationStyle, isNot(TextDecorationStyle.dotted));
    expect(styled[1].style!.decorationStyle, TextDecorationStyle.dotted);
  });

  testWidgets('AC7: saved patterns with diff and evidence survive a restart; '
      'delete works', (tester) async {
    await boot(tester, await readyServices());
    await tapKey(tester, 'try-example');
    await tapKey(tester, 'convert');
    await tapKey(tester, 'save');
    await tester.enterText(find.byKey(const Key('title-field')), 'Coaster');
    await tapKey(tester, 'title-save');

    await restart(tester);
    expect(find.text('Coaster'), findsOneWidget);
    await tapText(tester, 'Coaster');
    final c = engine.convert(examplePattern(), Dialect.uk);
    expect(summary(tester), Strings.summary(c.changedCount, c.ambiguousCount));
    await tester.tap(find.byKey(const Key('changes')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('change-row-0')), findsOneWidget);
    Navigator.of(tester.element(find.byKey(const Key('changes-list')))).pop();
    await tester.pumpAndSettle();

    // Rename.
    await tapKey(tester, 'rename');
    await tester.enterText(find.byKey(const Key('title-field')), 'Coaster 2');
    await tapKey(tester, 'title-save');
    await back(tester);
    expect(find.text('Coaster 2'), findsOneWidget);

    await tester.tap(find.byTooltip(Strings.delete));
    await tester.pumpAndSettle();
    await tapText(tester, Strings.delete);
    expect(find.text('Coaster 2'), findsNothing);
    expect(find.text(Strings.emptyTitle), findsOneWidget);
    await restart(tester);
    expect(find.text(Strings.emptyTitle), findsOneWidget);
  });

  testWidgets('AC7: at 100 saved patterns Save asks to delete one', (
    tester,
  ) async {
    resetPrefs(savedPrefs(maxSavedPatterns));
    await boot(tester, await readyServices());
    expect(find.text('Pattern 0'), findsOneWidget);
    await tapKey(tester, 'paste-pattern');
    await typePattern(tester, 'Granny square\n2 tr, miss 1');
    await tapKey(tester, 'convert');
    await tapKey(tester, 'save');
    expect(find.text(Strings.limitTitle), findsOneWidget);
    // Oldest first.
    await tapKey(tester, 'limit-p99');
    expect(find.byKey(const Key('title-field')), findsOneWidget);
    expect(
      tester
          .widget<TextField>(find.byKey(const Key('title-field')))
          .controller!
          .text,
      'Granny square',
    );
    await tapKey(tester, 'title-save');
    expect(find.text(Strings.saved), findsOneWidget);

    await restart(tester);
    await scrollToEnd(tester);
    expect(find.text('Pattern 99'), findsNothing);
    expect(find.text('Pattern 98'), findsOneWidget);
  });

  testWidgets('title is limited to 60 characters and cannot be empty', (
    tester,
  ) async {
    await boot(tester, await readyServices());
    await tapKey(tester, 'paste-pattern');
    await typePattern(tester, '${'A' * 80}\n2 tr, miss 1');
    await tapKey(tester, 'convert');
    await tapKey(tester, 'save');
    final field = tester.widget<TextField>(
      find.byKey(const Key('title-field')),
    );
    expect(field.controller!.text, 'A' * 60);
    expect(field.maxLength, 60);
    await tester.enterText(find.byKey(const Key('title-field')), '  ');
    await tester.pump();
    expect(find.text(Strings.errTitleEmpty), findsOneWidget);
    expect(isEnabled(tester, 'title-save'), isFalse);
  });

  testWidgets('AC6: shared text opens Detect prefilled (cold start)', (
    tester,
  ) async {
    final share = FakeShareChannel(pending: 'Row 1: 2 htr, miss 1');
    await boot(tester, await readyServices(), share: share);
    expect(find.text(Strings.detectTitle), findsOneWidget);
    expect(find.text('Row 1: 2 htr, miss 1'), findsOneWidget);
    expect(await verdictTitle(tester), 'Looks UK');
  });

  testWidgets('AC6: shared text while running opens a fresh Detect', (
    tester,
  ) async {
    final share = FakeShareChannel();
    await boot(tester, await readyServices(), share: share);
    await tester.tap(find.byTooltip(Strings.glossaryTitle));
    await tester.pumpAndSettle();
    share.shareIn('sc in each st, skip 1');
    await tester.pumpAndSettle();
    expect(find.text(Strings.detectTitle), findsOneWidget);
    expect(await verdictTitle(tester), 'Looks US');
    await back(tester);
    expect(find.text(Strings.emptyTitle), findsOneWidget);
  });

  testWidgets('Share sends the converted text; Copy writes the clipboard', (
    tester,
  ) async {
    final share = FakeShareChannel();
    await boot(tester, await readyServices(), share: share);
    await tapKey(tester, 'paste-pattern');
    await typePattern(tester, '2 tr, miss 1');
    await tapKey(tester, 'convert');
    await tapKey(tester, 'share');
    expect(share.shared, ['2 dc, skip 1']);
    await tapKey(tester, 'copy');
    expect(clipboard.writes, ['2 dc, skip 1']);
    expect(find.text(Strings.copied), findsOneWidget);
  });

  testWidgets('Paste pattern reads the clipboard into Detect', (tester) async {
    await boot(
      tester,
      await readyServices(),
      clipboardText: 'yo, sc in next st',
    );
    await tapKey(tester, 'paste-pattern');
    expect(find.text('yo, sc in next st'), findsOneWidget);
    expect(await verdictTitle(tester), 'Looks US');
  });

  testWidgets('Glossary: search, filter chips, filter survives restart', (
    tester,
  ) async {
    await boot(tester, await readyServices());
    await tester.tap(find.byTooltip(Strings.glossaryTitle));
    await tester.pumpAndSettle();
    expect(find.text(Strings.ukColumn), findsOneWidget);
    expect(find.byKey(const Key('glossary-dc_sc')), findsOneWidget);

    await tester.enterText(find.byKey(const Key('glossary-search')), 'htr');
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('glossary-htr_hdc')), findsOneWidget);
    expect(find.byKey(const Key('glossary-dc_sc')), findsNothing);
    await tester.enterText(find.byKey(const Key('glossary-search')), '');
    await tester.pumpAndSettle();

    await tapKey(tester, 'filter-hooks');
    await reveal(tester, find.byKey(const Key('glossary-hook_5')));
    expect(find.byKey(const Key('glossary-hook_5')), findsOneWidget);
    expect(find.byKey(const Key('glossary-dc_sc')), findsNothing);

    await restart(tester);
    await tester.tap(find.byTooltip(Strings.glossaryTitle));
    await tester.pumpAndSettle();
    final chip = tester.widget<FilterChip>(
      find.byKey(const Key('filter-hooks')),
    );
    expect(chip.selected, isTrue);
    await tapKey(tester, 'filter-hooks');
    await reveal(tester, find.byKey(const Key('glossary-dc_sc')));
    expect(find.byKey(const Key('glossary-dc_sc')), findsOneWidget);
  });

  testWidgets('Settings: policy, privacy options, licences, credits', (
    tester,
  ) async {
    await boot(tester, await readyServices());
    await tester.tap(find.byTooltip(Strings.settingsTitle));
    await tester.pumpAndSettle();
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Open-source licences'), findsOneWidget);
    await tapText(tester, Strings.credits);
    expect(find.text(Strings.creditsBody), findsOneWidget);
  });

  testWidgets('AC9: tap targets ≥ 48 dp on every screen but the inline '
      'terms', (tester) async {
    setPhone(tester, const Size(320, 640));
    final handle = tester.ensureSemantics();
    await boot(tester, await readyServices());
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await tester.tap(find.byTooltip(Strings.glossaryTitle));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await back(tester);
    await tester.tap(find.byTooltip(Strings.settingsTitle));
    await tester.pumpAndSettle();
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await back(tester);
    await tapKey(tester, 'try-example');
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await tapKey(tester, 'convert');
    // Result: every control except the inline terms (mirrored in Changes).
    for (final key in [
      'save',
      'copy',
      'share',
      'changes',
      'changes-button',
      'show-original',
    ]) {
      final size = tester.getSize(find.byKey(Key(key)));
      expect(size.width, greaterThanOrEqualTo(48), reason: key);
      expect(size.height, greaterThanOrEqualTo(48), reason: key);
    }
    handle.dispose();
  });

  testWidgets('dark mode renders Detect and Result', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await boot(tester, await readyServices());
    await tapKey(tester, 'try-example');
    expect(await verdictTitle(tester), 'Looks UK');
    await tapKey(tester, 'convert');
    expect(find.byKey(const Key('summary')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

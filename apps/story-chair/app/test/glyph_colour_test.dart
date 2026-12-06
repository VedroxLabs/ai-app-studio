import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:baithak_voice/app/theme.dart';
import 'package:baithak_voice/features/common/widgets.dart';
import 'package:baithak_voice/features/core/services.dart';
import 'package:baithak_voice/theme/bv_palette.dart';

import 'helpers.dart';

Color? glyphColour(WidgetTester tester, Finder glyph) => tester
    .widget<Image>(find.descendant(of: glyph, matching: find.byType(Image)))
    .color;

void main() {
  testWidgets('Saved tick and mic glyphs are maroon, never black', (
    tester,
  ) async {
    final h = Harness(onRequest: MicStatus.granted);
    addTearDown(h.dispose);
    await h.pump(tester, prefs: Harness.returning(micExplained: false));
    await tester.tap(find.byKey(const Key('speak')));
    await tester.pumpAndSettle();
    expect(
      glyphColour(tester, find.byKey(const Key('mic-explain-glyph'))),
      BvPalette.deepMaroon,
    );
    await tester.tap(find.text(en.continueLabel));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('stop')));
    await tester.pumpAndSettle();
    expect(
      glyphColour(tester, find.byKey(const Key('saved-glyph'))),
      BvPalette.deepMaroon,
    );
  });

  testWidgets('a glyph with no colour takes the theme colour, not black', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: const Scaffold(body: GlyphIcon(Glyph.saved, key: Key('g'))),
      ),
    );
    final c = glyphColour(tester, find.byKey(const Key('g')));
    expect(c, BvPalette.deepMaroon);
    expect(c, isNot(const Color(0xFF000000)));
    expect(c, isNot(const Color(0xDD000000)));
  });
}

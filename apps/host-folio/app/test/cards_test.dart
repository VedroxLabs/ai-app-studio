import 'dart:convert';
import 'dart:io';
import 'dart:ui' show Rect;

import 'package:flutter_test/flutter_test.dart';
import 'package:host_folio/features/cards/card_export.dart';
import 'package:host_folio/features/cards/card_layouts.dart';
import 'package:host_folio/features/cards/card_ops.dart';
import 'package:host_folio/features/cards/card_pages.dart';
import 'package:host_folio/features/cards/card_painter.dart';
import 'package:host_folio/features/cards/card_pdf.dart';
import 'package:host_folio/features/data/folio_controller.dart';
import 'package:host_folio/features/edition/edition_code.dart';

import 'support.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('8 layouts match assets/cards/layouts.json; 2 Founding-only', () {
    final json = jsonDecode(
      File('assets/cards/layouts.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final layouts = json['layouts'] as Map<String, dynamic>;
    expect(cardLayouts, hasLength(8));
    for (final l in cardLayouts) {
      final j = layouts[l.id] as Map<String, dynamic>;
      expect(j['type'], l.type.name);
      expect(j['foundingOnly'], l.foundingOnly);
      expect(j['face'], [l.width, l.height]);
    }
    for (final t in CardType.values) {
      expect(layoutsFor(t, hasCode: false).length, greaterThanOrEqualTo(2));
      expect(layoutsFor(t, hasCode: false).any((l) => l.foundingOnly), isFalse);
    }
    expect(cardLayouts.where((l) => l.foundingOnly), hasLength(2));
  });

  test('>= 8 crest styles, slots match crests.json, files exist', () {
    final json = jsonDecode(
      File('assets/crests/crests.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    final styles = json['styles'] as Map<String, dynamic>;
    expect(Crests.styles.length, greaterThanOrEqualTo(8));
    for (final s in Crests.styles) {
      final slot = styles[s]['slot'] as Map<String, dynamic>;
      expect(Crests.slots[s], (slot['cx'], slot['cy'], slot['w'], slot['h']));
      expect(File(Crests.asset(s)).existsSync(), isTrue);
    }
  });

  test('monogram fits its slot for 1, 2 and 3 initials', () {
    for (final initials in ['H', 'EV', 'MWM']) {
      final ops = monogramOps(
        initials,
        'ring',
        const Rect.fromLTWH(0, 0, 200, 200),
      );
      final letters = ops.whereType<TextOp>().toList();
      expect(letters, hasLength(initials.length));
      if (initials.length == 3) {
        expect(letters[1].size, greaterThan(letters[0].size));
      }
    }
  });

  test(
    'all 3 card types export to PDF on A4, Letter and A5, offline',
    () async {
      final c = await sampleController();
      final d = c.folio.dinners['sample-d2']!;
      final fonts = await PdfFonts.load();
      for (final layout in cardLayouts.where((l) => !l.foundingOnly)) {
        for (final paper in PaperSize.values) {
          final pages = paginate(cardFaces(c, d, layout), layout.type, paper);
          expect(pages, isNotEmpty);
          final sw = Stopwatch()..start();
          final pdf = await buildCardsPdf(pages, fonts: fonts);
          if (layout.type == CardType.menu) {
            expect(sw.elapsedMilliseconds, lessThan(3000));
          }
          expect(utf8.decode(pdf.sublist(0, 5)), '%PDF-');
          expect(pdf.length, greaterThan(2000));
          // Bundled fonts are embedded.
          expect(latin1.decode(pdf).contains('FontFile2'), isTrue);
        }
      }
      // Place cards print as tent folds: two faces per card, one rotated.
      final tent = paginate(
        cardFaces(c, d, layoutById('place-tent')),
        CardType.place,
        PaperSize.a4,
      );
      expect(tent.expand((p) => p.faces).where((f) => f.rotated), hasLength(4));
    },
  );

  test('menu content lists courses with dishes only', () async {
    final c = await sampleController();
    final d = c.folio.dinners['sample-d1']!;
    final content = cardContent(c, d, layoutById('menu-salon'));
    expect(content.menu.map((m) => m.$1), [
      'Starter',
      'Main',
      'Dessert',
      'Coffee & tea',
    ]);
    expect(content.seal, isNull);
  });

  test('seal appears with a code; Founding layouts carry it', () async {
    final (signer, _) = await EditionSigner.generate();
    final verifier = EditionVerifier(await signer.publicKey(isTest: true));
    final c = await sampleController(verifier: verifier);
    await c.enterCode(await EditionIssuer(signer, []).issueFounding(47, 'd'));
    final d = c.folio.dinners['sample-d1']!;
    expect(layoutsFor(CardType.menu, hasCode: true).length, 3);
    final face = buildFace(
      layoutById('founding-menu'),
      cardContent(c, d, layoutById('founding-menu')),
    );
    expect(
      face.ops.whereType<SvgOp>().map((s) => s.asset),
      contains('assets/seals/founding.svg'),
    );
    expect(face.ops.whereType<TextOp>().map((t) => t.text), contains('047'));
    await c.setShowSeal(false);
    expect(cardContent(c, d, layoutById('menu-salon')).seal, isNull);
    expect(cardContent(c, d, layoutById('founding-menu')).seal, isNotNull);
  });

  testWidgets('PNG export renders each type with the monogram', (tester) async {
    final c = await sampleController();
    final d = c.folio.dinners['sample-d1']!;
    await tester.runAsync(() async {
      for (final id in ['menu-salon', 'place-corner', 'thanks-fold']) {
        final layout = layoutById(id);
        final guest = layout.type == CardType.menu ? null : d.guestIds.first;
        final png = await renderFacePng(
          buildFace(layout, cardContent(c, d, layout, guestId: guest)),
          pxPerMm: 4,
        );
        expect(png.sublist(1, 4), [0x50, 0x4E, 0x47]);
      }
    });
  });
}

import 'dart:math';

import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import 'card_ops.dart';
import 'card_pages.dart';
import 'card_painter.dart';

const _mmToPt = 72 / 25.4;

/// The bundled OFL fonts, embedded in every PDF (no runtime font fetch).
class PdfFonts {
  PdfFonts(
    this.serif,
    this.serifSemi,
    this.serifItalic,
    this.sans,
    this.sansSemi,
  );

  final pw.Font serif, serifSemi, serifItalic, sans, sansSemi;

  static PdfFonts? _cached;

  static Future<PdfFonts> load([AssetBundle? bundle]) async {
    if (_cached != null && bundle == null) return _cached!;
    final b = bundle ?? rootBundle;
    Future<pw.Font> f(String name) async =>
        pw.Font.ttf(await b.load('assets/fonts/$name.ttf'));
    final fonts = PdfFonts(
      await f('CormorantGaramond-Medium'),
      await f('CormorantGaramond-SemiBold'),
      await f('CormorantGaramond-MediumItalic'),
      await f('Inter-Regular'),
      await f('Inter-SemiBold'),
    );
    if (bundle == null) _cached = fonts;
    return fonts;
  }

  pw.Font of(CardFont font) => switch (font) {
    CardFont.serif => serif,
    CardFont.serifSemi => serifSemi,
    CardFont.serifItalic => serifItalic,
    CardFont.sans => sans,
    CardFont.sansSemi => sansSemi,
  };
}

PdfColor _c(Color c) => PdfColor.fromInt(c.toARGB32());

pw.TextAlign _align(TextAlign a) => switch (a) {
  TextAlign.left || TextAlign.start => pw.TextAlign.left,
  TextAlign.right || TextAlign.end => pw.TextAlign.right,
  _ => pw.TextAlign.center,
};

/// Widgets for [ops] at [s] points per millimetre, offset by ([ox], [oy]) mm.
List<pw.Widget> _opsWidgets(
  List<CardOp> ops,
  double s,
  PdfFonts fonts,
  Map<String, String> svg,
) {
  final out = <pw.Widget>[];
  for (final op in ops) {
    switch (op) {
      case TextOp():
        // pw.Text puts the first baseline at the font's hhea ascent, which
        // is what the layout metrics (CardMetrics) assume.
        final font = fonts.of(op.font);
        out.add(
          pw.Positioned(
            left: op.x * s,
            top: op.y * s,
            child: pw.SizedBox(
              width: op.w * s,
              child: pw.Text(
                op.text,
                textAlign: _align(op.align),
                maxLines: op.maxLines,
                style: pw.TextStyle(
                  font: font,
                  fontSize: op.size * s,
                  color: _c(op.color),
                  letterSpacing: op.tracking * op.size * s,
                  lineSpacing: 0,
                ),
              ),
            ),
          ),
        );
      case LineOp():
        out.add(
          pw.Positioned(
            left: 0,
            top: 0,
            child: pw.CustomPaint(
              size: PdfPoint(
                max(op.x1, op.x2) * s + 1,
                max(op.y1, op.y2) * s + 1,
              ),
              painter: (canvas, size) {
                // CustomPaint has a bottom-left origin.
                final h = size.y;
                canvas
                  ..setStrokeColor(_c(op.color))
                  ..setLineWidth(op.width * s);
                if (op.dashed) canvas.setLineDashPattern([2 * s, 1.5 * s]);
                canvas
                  ..moveTo(op.x1 * s, h - op.y1 * s)
                  ..lineTo(op.x2 * s, h - op.y2 * s)
                  ..strokePath();
                if (op.dashed) canvas.setLineDashPattern();
              },
            ),
          ),
        );
      case RectOp():
        out.add(
          pw.Positioned(
            left: op.rect.left * s,
            top: op.rect.top * s,
            child: pw.Container(
              width: op.rect.width * s,
              height: op.rect.height * s,
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: _c(op.color), width: op.width * s),
              ),
            ),
          ),
        );
      case CircleOp():
        out.add(
          pw.Positioned(
            left: (op.cx - op.r) * s,
            top: (op.cy - op.r) * s,
            child: pw.Container(
              width: op.r * 2 * s,
              height: op.r * 2 * s,
              decoration: pw.BoxDecoration(
                color: _c(op.color),
                shape: pw.BoxShape.circle,
              ),
            ),
          ),
        );
      case SvgOp():
        final text = svg[op.asset];
        if (text == null) continue;
        out.add(
          pw.Positioned(
            left: op.rect.left * s,
            top: op.rect.top * s,
            child: pw.SizedBox(
              width: op.rect.width * s,
              height: op.rect.height * s,
              child: pw.SvgImage(svg: text, fit: pw.BoxFit.fill),
            ),
          ),
        );
    }
  }
  return out;
}

/// Writes [pages] to a PDF with the bundled fonts. Offline.
Future<Uint8List> buildCardsPdf(
  List<CardPage> pages, {
  PdfFonts? fonts,
  CardArt? art,
  String title = 'Host Folio cards',
}) async {
  final f = fonts ?? await PdfFonts.load();
  final a = art ?? CardArt.shared;
  final svg = <String, String>{};
  for (final page in pages) {
    for (final asset in svgAssets(page.faces.expand((p) => p.face.ops))) {
      svg[asset] = await a.svg(asset);
    }
  }
  final doc = pw.Document(title: title, creator: 'Host Folio');
  for (final page in pages) {
    doc.addPage(
      pw.Page(
        pageFormat: PdfPageFormat(page.width * _mmToPt, page.height * _mmToPt),
        margin: pw.EdgeInsets.zero,
        build: (context) => pw.Stack(
          children: [
            for (final placed in page.faces)
              pw.Positioned(
                left: placed.x * _mmToPt,
                top: placed.y * _mmToPt,
                child: _face(placed, f, svg),
              ),
            ..._opsWidgets(page.extra, _mmToPt, f, svg),
          ],
        ),
      ),
    );
  }
  return doc.save();
}

pw.Widget _face(PlacedFace placed, PdfFonts fonts, Map<String, String> svg) {
  final s = placed.scale * _mmToPt;
  final body = pw.SizedBox(
    width: placed.face.width * s,
    height: placed.face.height * s,
    child: pw.Stack(
      overflow: pw.Overflow.clip,
      children: _opsWidgets(placed.face.ops, s, fonts, svg),
    ),
  );
  return placed.rotated ? pw.Transform.rotate(angle: pi, child: body) : body;
}

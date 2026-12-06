import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../theme/gr_palette.dart';
import '../hisaab/hisaab_card.dart';
import '../register/day.dart';
import '../register/models.dart';
import '../register/register_controller.dart';
import 'pdf_writer.dart';

/// One month row of the year PDF.
class YearRow {
  const YearRow({
    required this.month,
    required this.counted,
    required this.usual,
    required this.changed,
    required this.register,
    required this.settled,
  });

  final Month month;
  final bool counted;
  final int usual;
  final int changed;
  final double register;
  final bool settled;
}

/// One page per vendor (ASSETS.md "Year PDF page").
class YearPageData {
  const YearPageData({
    required this.year,
    required this.title,
    required this.subtitle,
    required this.rows,
    required this.page,
    required this.pages,
  });

  final int year;
  final String title;
  final String subtitle;
  final List<YearRow> rows;
  final int page;
  final int pages;

  static List<YearPageData> fromRegister(
    RegisterController reg,
    int year, {
    required String Function(Vendor) title,
    required String subtitle,
  }) {
    final vendors = reg.vendors;
    return [
      for (var i = 0; i < vendors.length; i++)
        YearPageData(
          year: year,
          title: title(vendors[i]),
          subtitle: subtitle,
          page: i + 1,
          pages: vendors.length,
          rows: [
            for (var m = 1; m <= 12; m++)
              () {
                final month = Month(year, m);
                final v = vendors[i];
                final counted = !month.last.isBefore(v.start);
                final bill = reg.bill(v, month);
                return YearRow(
                  month: month,
                  counted: counted,
                  usual: bill.usualDays,
                  changed: bill.changedDays,
                  register: bill.total,
                  settled: reg.settlement(v.id, month) != null,
                );
              }(),
          ],
        ),
    ];
  }
}

/// A4 portrait page at 150 dpi: ruled white page, margin double rule, title,
/// 12 month rows (Usual, Changed, Register ₹, Settled ✓), page footer.
/// No ads or ad-like elements (compliance GR-6).
class YearPagePainter extends CustomPainter {
  YearPagePainter(this.data, this.fmt);

  final YearPageData data;
  final Fmt fmt;

  static const Size canvasSize = Size(1240, 1754);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / canvasSize.width);
    const w = 1240.0;
    const h = 1754.0;
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, w, h),
      Paint()..color = const Color(0xFFFFFFFF),
    );
    final rule = Paint()
      ..color = GrPalette.ruleLine
      ..strokeWidth = 2;
    for (var y = 300.0; y < h; y += 96) {
      canvas.drawLine(Offset(0, y), Offset(w, y), rule);
    }
    final margin = Paint()
      ..color = GrPalette.marginRule
      ..strokeWidth = 2;
    canvas.drawLine(const Offset(130, 0), const Offset(130, h), margin);
    canvas.drawLine(const Offset(136, 0), const Offset(136, h), margin);
    _t(
      canvas,
      '${fmt.digits('${data.year}')} · ${data.title}',
      200,
      110,
      56,
      bold: true,
      maxW: 980,
    );
    _t(canvas, data.subtitle, 200, 198, 30, color: GrPalette.pencilGrey);
    const cols = [200.0, 380.0, 540.0, 720.0, 960.0];
    const headers = ['Month', 'Usual', 'Changed', 'Register', 'Settled'];
    const widths = [180.0, 140.0, 140.0, 180.0, 160.0];
    for (var i = 0; i < headers.length; i++) {
      _t(
        canvas,
        headers[i],
        cols[i],
        252,
        26,
        bold: true,
        maxW: widths[i],
        right: i > 0,
      );
    }
    for (var i = 0; i < data.rows.length; i++) {
      final r = data.rows[i];
      final y = 325.0 + i * 96;
      _t(
        canvas,
        CalendarNames.monthsShortEn[r.month.month - 1],
        cols[0],
        y,
        30,
        maxW: widths[0],
      );
      if (!r.counted) continue;
      _t(
        canvas,
        fmt.digits('${r.usual}'),
        cols[1],
        y,
        30,
        maxW: widths[1],
        right: true,
      );
      _t(
        canvas,
        fmt.digits('${r.changed}'),
        cols[2],
        y,
        30,
        maxW: widths[2],
        right: true,
      );
      _t(
        canvas,
        fmt.rupees(r.register),
        cols[3],
        y,
        30,
        maxW: widths[3],
        right: true,
      );
      if (r.settled) {
        final c = Offset(cols[4] + widths[4] - 30, y + 20);
        final p = Path()
          ..moveTo(c.dx - 20, c.dy)
          ..lineTo(c.dx - 5, c.dy + 15)
          ..lineTo(c.dx + 20, c.dy - 17);
        canvas.drawPath(
          p,
          Paint()
            ..color = GrPalette.tickGreen
            ..style = PaintingStyle.stroke
            ..strokeWidth = 7
            ..strokeCap = StrokeCap.round,
        );
      }
    }
    _t(
      canvas,
      '${FixedText.appName} · page ${fmt.digits('${data.page}')} of '
      '${fmt.digits('${data.pages}')}',
      200,
      1622,
      24,
      color: GrPalette.pencilGrey,
    );
    canvas.restore();
  }

  static void _t(
    Canvas canvas,
    String text,
    double x,
    double y,
    double size, {
    bool bold = false,
    Color color = GrPalette.inkBlue,
    double? maxW,
    bool right = false,
  }) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          fontSize: size,
          color: color,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
          fontFamilyFallback: AppTheme.fallback,
        ),
      ),
      textDirection: TextDirection.ltr,
      textAlign: right ? TextAlign.right : TextAlign.left,
      maxLines: 1,
      ellipsis: '…',
    )..layout(minWidth: maxW ?? 0, maxWidth: maxW ?? double.infinity);
    tp.paint(canvas, Offset(x, y));
    tp.dispose();
  }

  @override
  bool shouldRepaint(YearPagePainter old) => true;
}

/// Makes the year PDF bytes. An interface so widget tests can skip the
/// raster work.
abstract class YearPdfMaker {
  Future<Uint8List> make(List<YearPageData> pages, Fmt fmt);
}

class RasterYearPdfMaker implements YearPdfMaker {
  @override
  Future<Uint8List> make(List<YearPageData> pages, Fmt fmt) async {
    final raster = <RasterPage>[];
    for (final p in pages) {
      final image = await renderImage(
        YearPagePainter(p, fmt),
        YearPagePainter.canvasSize,
      );
      final rgba = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      raster.add(
        RasterPage.fromRgba(
          image.width,
          image.height,
          rgba!.buffer.asUint8List(),
        ),
      );
      image.dispose();
    }
    return PdfWriter.build(raster);
  }
}

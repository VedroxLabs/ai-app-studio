import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../theme/gr_palette.dart';
import '../register/bill.dart';
import '../register/day.dart';
import '../register/models.dart';

/// Everything drawn on a Hisaab card. Built from the register, never from
/// ads or anything ad-like (compliance GR-6).
class HisaabCardData {
  const HisaabCardData({
    required this.bill,
    required this.title,
    required this.subtitle,
    required this.asked,
    required this.paid,
    required this.fmt,
  });

  final MonthBill bill;

  /// "दूध · Doodh".
  final String title;

  /// "Sharma ghar · 1.5 L रोज़ · ₹ 64 / L".
  final String subtitle;
  final double asked;
  final bool paid;
  final Fmt fmt;

  Month get month => bill.month;
  double get register => bill.total.roundToDouble();
  double get difference => asked - register;
}

/// Vertical layout of the Hisaab card in 1080 × 1350 space. The "Paid ✓"
/// stamp sits in its own band below the double rule, right of the footer,
/// so it never covers the totals (store screenshot bug). The card is drawn
/// without the system text scale, so the layout holds at any font size.
class HisaabCardLayout {
  HisaabCardLayout._(this.rows);

  factory HisaabCardLayout.forMonth(Month m) {
    final lead = m.first.weekday - 1;
    return HisaabCardLayout._(((lead + m.length) / 7).ceil());
  }

  final int rows;

  static const double x0 = HisaabCardSpec.contentX;
  static const double right = HisaabCardSpec.width - 110;
  static const double pageBottom =
      HisaabCardSpec.height - HisaabCardSpec.pageInset;
  static const double totalsStep = 56;

  /// Totals text is at most this tall (40 px bold, Devanagari included).
  static const double totalsTextH = 56;

  double get cellH => rows > 5 ? 84.0 : 96.0;
  double get gridBottom =>
      HisaabCardSpec.gridTop + 44 + rows * (cellH + HisaabCardSpec.cellGap);
  double get legendY => gridBottom + 12;
  double get rowsTop => gridBottom + 64;
  double totalsRowY(int i) => rowsTop + i * totalsStep;

  /// Top of the double rule closing the totals.
  double get ruleY => rowsTop + 3 * totalsStep + 4;

  /// Footer text (app name), left of the stamp.
  double get footerY => pageBottom - 50;

  /// Area of the last totals row (Difference).
  Rect get differenceRect =>
      Rect.fromLTRB(x0, totalsRowY(2), right, totalsRowY(2) + totalsTextH);

  static final double _sin = math.sin(
    HisaabCardSpec.stampTurnDegrees.abs() * math.pi / 180,
  );
  static final double _cos = math.cos(
    HisaabCardSpec.stampTurnDegrees.abs() * math.pi / 180,
  );

  /// Unscaled bounding box of the rotated stamp.
  static Size get _stampBox => Size(
    HisaabCardSpec.stampW * _cos + HisaabCardSpec.stampH * _sin + 8,
    HisaabCardSpec.stampW * _sin + HisaabCardSpec.stampH * _cos + 8,
  );

  double get _bandTop => ruleY + 8 + 14;
  double get _bandBottom => pageBottom - 8;

  /// Shrinks the stamp to fit the band under the rule (never enlarges).
  double get stampScale =>
      math.min(1.0, (_bandBottom - _bandTop) / _stampBox.height);

  Offset get stampCenter {
    final box = _stampBox * stampScale;
    return Offset(right - box.width / 2, _bandTop + box.height / 2);
  }

  /// Axis-aligned bounds of the rotated, scaled stamp.
  Rect get stampBounds {
    final box = _stampBox * stampScale;
    return Rect.fromCenter(
      center: stampCenter,
      width: box.width,
      height: box.height,
    );
  }
}

/// Our own register-page card (ASSETS.md "Hisaab card"): ruled page,
/// margin double rule, dog-ear corner, Monday-first day grid, legend,
/// Register / Vendor asked / Difference closed by a double rule, and a
/// rotated rounded-rectangle "Paid ✓" label. Drawn in 1080 × 1350 space.
class HisaabCardPainter extends CustomPainter {
  HisaabCardPainter(this.data);

  final HisaabCardData data;

  static const Size canvasSize = Size(
    HisaabCardSpec.width,
    HisaabCardSpec.height,
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(size.width / HisaabCardSpec.width);
    _paint(canvas);
    canvas.restore();
  }

  void _paint(Canvas canvas) {
    const w = HisaabCardSpec.width;
    const h = HisaabCardSpec.height;
    const inset = HisaabCardSpec.pageInset;
    const ear = HisaabCardSpec.dogEar;
    final fmt = data.fmt;
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, w, h),
      Paint()..color = GrPalette.notebookCream,
    );
    final page = Path()
      ..moveTo(inset, inset)
      ..lineTo(w - inset - ear, inset)
      ..lineTo(w - inset, inset + ear)
      ..lineTo(w - inset, h - inset)
      ..lineTo(inset, h - inset)
      ..close();
    canvas.drawPath(page, Paint()..color = GrPalette.paper);
    // Ruled lines.
    final rule = Paint()
      ..color = GrPalette.ruleLine
      ..strokeWidth = 2;
    canvas.save();
    canvas.clipPath(page);
    for (
      var y = HisaabCardSpec.firstRuleY;
      y < h - inset;
      y += HisaabCardSpec.ruleStep
    ) {
      canvas.drawLine(Offset(inset, y), Offset(w - inset, y), rule);
    }
    canvas.restore();
    // Margin double rule.
    final margin = Paint()
      ..color = GrPalette.marginRule
      ..strokeWidth = 2;
    for (final x in [
      HisaabCardSpec.marginRuleX,
      HisaabCardSpec.marginRuleX + 6,
    ]) {
      canvas.drawLine(Offset(x, inset), Offset(x, h - inset), margin);
    }
    // Dog-ear.
    final earPath = Path()
      ..moveTo(w - inset - ear, inset)
      ..lineTo(w - inset - ear, inset + ear)
      ..lineTo(w - inset, inset + ear)
      ..close();
    canvas.drawPath(earPath, Paint()..color = GrPalette.dogEar);
    final border = Paint()
      ..color = GrPalette.inkBlue
      ..style = PaintingStyle.stroke
      ..strokeWidth = HisaabCardSpec.pageBorder;
    canvas.drawPath(page, border);
    canvas.drawPath(earPath, border);

    const x0 = HisaabCardSpec.contentX;
    const textW = w - x0 - 110;
    _text(
      canvas,
      fmt.monthBoth(data.month),
      x0,
      88,
      42,
      bold: true,
      maxW: textW,
    );
    _text(canvas, data.title, x0, 152, 66, bold: true, maxW: textW);
    _text(
      canvas,
      data.subtitle,
      x0,
      240,
      32,
      color: GrPalette.pencilGrey,
      maxW: textW,
    );

    // Grid.
    final days = Day.monthDays(data.month.year, data.month.month);
    final lead = days.first.weekday - 1;
    final layout = HisaabCardLayout.forMonth(data.month);
    // cellW is the column step (as in the reference render); the drawn
    // cell is one gap narrower, so 7 columns stay inside the page.
    const step = HisaabCardSpec.cellW;
    const cellW = step - HisaabCardSpec.cellGap;
    final cellH = layout.cellH;
    const gap = HisaabCardSpec.cellGap;
    const gridTop = HisaabCardSpec.gridTop;
    for (var i = 0; i < 7; i++) {
      _text(
        canvas,
        CalendarNames.weekdaysEn[i],
        x0 + i * step + 12,
        gridTop - 4,
        28,
        bold: true,
        color: GrPalette.pencilGrey,
      );
    }
    final byDay = {for (final d in data.bill.days) d.day: d};
    final cellBorder = Paint()
      ..color = GrPalette.ruleLine
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    for (var i = 0; i < days.length; i++) {
      final slot = lead + i;
      final cx = x0 + (slot % 7) * step;
      final cy = gridTop + 44 + (slot ~/ 7) * (cellH + gap);
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(cx, cy, cellW, cellH),
        const Radius.circular(HisaabCardSpec.cellRadius),
      );
      canvas.drawRRect(rect, Paint()..color = GrPalette.paper);
      canvas.drawRRect(rect, cellBorder);
      _text(
        canvas,
        fmt.digits('${days[i].day}'),
        cx + 10,
        cy + 6,
        24,
        color: GrPalette.pencilGrey,
      );
      final bd = byDay[days[i]];
      if (bd == null) continue; // Before the vendor's start.
      final markCenter = Offset(cx + cellW * 0.62, cy + cellH * 0.62);
      switch (bd.mark) {
        case null:
          _tick(canvas, markCenter, 26, GrPalette.tickGreen);
        case DayMark.changed:
          _text(
            canvas,
            _qtyLabel(bd.qty),
            cx + 8,
            cy + cellH * 0.38,
            34,
            bold: true,
            maxW: cellW - 14,
            align: TextAlign.right,
          );
        case DayMark.absent:
          canvas.drawLine(
            markCenter.translate(-18, 0),
            markCenter.translate(18, 0),
            Paint()
              ..color = GrPalette.inkBlue
              ..strokeWidth = 6,
          );
        case DayMark.leave:
          _text(
            canvas,
            'छु',
            cx + 8,
            cy + cellH * 0.32,
            36,
            bold: true,
            maxW: cellW - 24,
            align: TextAlign.right,
          );
      }
    }

    // Legend.
    final usual = data.bill.vendor.shape == ServiceShape.presence
        ? 'आया · Came'
        : _qtyLabel(data.bill.vendor.usual);
    _text(
      canvas,
      '✓ $usual   ·   — नहीं आया · Didn\'t come   ·   छु छुट्टी · Leave',
      x0,
      layout.legendY,
      26,
      color: GrPalette.pencilGrey,
      maxW: textW + 40,
    );

    // Totals.
    final lines = [
      ('रजिस्टर · Register', fmt.rupees(data.register)),
      ('वेंडर ने माँगा · Vendor asked', fmt.rupees(data.asked)),
      ('फ़र्क · Difference', fmt.rupees(data.difference, signed: true)),
    ];
    for (var i = 0; i < lines.length; i++) {
      final y = layout.totalsRowY(i);
      _text(canvas, lines[i].$1, x0, y, 36, maxW: 560);
      _text(
        canvas,
        lines[i].$2,
        x0,
        y,
        40,
        bold: true,
        maxW: w - x0 - 110,
        align: TextAlign.right,
      );
    }
    final ruleY = layout.ruleY;
    final ink = Paint()
      ..color = GrPalette.inkBlue
      ..strokeWidth = 3;
    canvas.drawLine(Offset(x0, ruleY), Offset(w - 110, ruleY), ink);
    canvas.drawLine(Offset(x0, ruleY + 8), Offset(w - 110, ruleY + 8), ink);
    _text(
      canvas,
      '${FixedText.appNameHi} · ${FixedText.appName}',
      x0,
      layout.footerY,
      28,
      color: GrPalette.pencilGrey,
      maxW: layout.stampBounds.left - x0 - 16,
    );
    if (data.paid) _stamp(canvas, layout.stampCenter, layout.stampScale);
  }

  String _qtyLabel(double q) =>
      '${data.fmt.qty(q)} ${data.bill.vendor.unit}'.trim();

  void _stamp(Canvas canvas, Offset center, double scale) {
    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.scale(scale);
    canvas.rotate(HisaabCardSpec.stampTurnDegrees * math.pi / 180);
    final paint = Paint()
      ..color = GrPalette.tickGreen
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6;
    const sw = HisaabCardSpec.stampW;
    const sh = HisaabCardSpec.stampH;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-sw / 2, -sh / 2, sw, sh),
        const Radius.circular(14),
      ),
      paint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-sw / 2 + 10, -sh / 2 + 10, sw - 20, sh - 20),
        const Radius.circular(8),
      ),
      paint..strokeWidth = 2,
    );
    _text(
      canvas,
      'Paid',
      -sw / 2 + 30,
      -30,
      50,
      bold: true,
      color: GrPalette.tickGreen,
    );
    _tick(canvas, const Offset(sw / 2 - 62, 0), 24, GrPalette.tickGreen);
    canvas.restore();
  }

  static void _tick(Canvas canvas, Offset c, double s, Color color) {
    final p = Path()
      ..moveTo(c.dx - s, c.dy)
      ..lineTo(c.dx - s * 0.25, c.dy + s * 0.75)
      ..lineTo(c.dx + s, c.dy - s * 0.85);
    canvas.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = s * 0.32
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }

  static void _text(
    Canvas canvas,
    String text,
    double x,
    double y,
    double size, {
    bool bold = false,
    Color color = GrPalette.inkBlue,
    double? maxW,
    TextAlign align = TextAlign.left,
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
      textAlign: align,
      maxLines: 1,
      ellipsis: '…',
    )..layout(minWidth: maxW ?? 0, maxWidth: maxW ?? double.infinity);
    tp.paint(canvas, Offset(x, y));
    tp.dispose();
  }

  @override
  bool shouldRepaint(HisaabCardPainter old) => old.data != data;
}

/// On-screen preview of the card.
class HisaabCard extends StatelessWidget {
  const HisaabCard({super.key, required this.data});

  final HisaabCardData data;

  @override
  Widget build(BuildContext context) {
    return AspectRatio(
      aspectRatio: HisaabCardSpec.width / HisaabCardSpec.height,
      child: CustomPaint(painter: HisaabCardPainter(data)),
    );
  }
}

/// Renders [painter] off-screen at [size] and returns PNG bytes.
Future<Uint8List> renderPng(CustomPainter painter, Size size) async {
  final image = await renderImage(painter, size);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return bytes!.buffer.asUint8List();
}

Future<ui.Image> renderImage(CustomPainter painter, Size size) {
  final recorder = ui.PictureRecorder();
  painter.paint(Canvas(recorder), size);
  final picture = recorder.endRecording();
  return picture.toImage(size.width.round(), size.height.round());
}

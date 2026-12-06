import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/painting.dart';

import '../../app/strings.dart';
import '../../theme/bv_palette.dart';
import '../core/services.dart';

/// Draws the 1080 x 1350 picture card (`StoryCardSpec`, reference
/// `art/design/story-card.png`): maroon band with an ivory arch, marigold
/// armchair, question, the other language, voice-bar strip, maroon footer.
class CanvasCardRenderer implements CardRenderer {
  const CanvasCardRenderer();

  @override
  Future<Uint8List> render(CardData data) async {
    final recorder = ui.PictureRecorder();
    paintStoryCard(Canvas(recorder), data);
    final picture = recorder.endRecording();
    final image = await picture.toImage(
      StoryCardSpec.width.toInt(),
      StoryCardSpec.height.toInt(),
    );
    final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
    image.dispose();
    picture.dispose();
    return bytes!.buffer.asUint8List();
  }
}

TextStyle _style(double size, Color color, {bool bold = false}) => TextStyle(
  fontFamily: 'NotoSans',
  fontFamilyFallback: const ['NotoSansDevanagari'],
  fontSize: size,
  height: 1.35,
  color: color,
  fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
);

double _text(
  Canvas canvas,
  String text,
  TextStyle style,
  double top, {
  double margin = StoryCardSpec.sideMargin,
  int? maxLines,
}) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: style),
    textAlign: TextAlign.center,
    textDirection: TextDirection.ltr,
    maxLines: maxLines,
    ellipsis: maxLines == null ? null : '…',
  )..layout(maxWidth: StoryCardSpec.width - 2 * margin);
  painter.paint(canvas, Offset((StoryCardSpec.width - painter.width) / 2, top));
  final h = painter.height;
  painter.dispose();
  return h;
}

/// Paints the card. Public so a test can paint it without the engine's PNG
/// encoder.
void paintStoryCard(Canvas canvas, CardData data) {
  const w = StoryCardSpec.width;
  const h = StoryCardSpec.height;
  final fill = Paint();

  canvas.drawRect(
    const Rect.fromLTWH(0, 0, w, h),
    fill..color = BvPalette.warmIvory,
  );

  // Top band with an ivory arch (the sitting-room doorway).
  canvas.drawRect(
    const Rect.fromLTWH(0, 0, w, StoryCardSpec.topBand),
    fill..color = BvPalette.deepMaroon,
  );
  const inset = StoryCardSpec.archInset;
  final arch = Path()
    ..moveTo(inset, StoryCardSpec.topBand)
    ..lineTo(inset, 300)
    ..quadraticBezierTo(inset, 120, w / 2, 120)
    ..quadraticBezierTo(w - inset, 120, w - inset, 300)
    ..lineTo(w - inset, StoryCardSpec.topBand)
    ..close();
  canvas.drawPath(arch, fill..color = BvPalette.warmIvory);

  _paintChair(canvas, const Offset(w / 2, 205), StoryCardSpec.chairSize);

  _text(
    canvas,
    const Strings(AppLang.en).cardHeading,
    _style(34, BvPalette.warmBrown, bold: true),
    StoryCardSpec.topBand + 70,
  );

  var y = StoryCardSpec.questionTop;
  y += _text(
    canvas,
    data.question,
    _style(StoryCardSpec.questionSize, BvPalette.deepMaroon, bold: true),
    y,
    maxLines: 6,
  );
  if (data.otherQuestion.isNotEmpty) {
    y += 30;
    _text(
      canvas,
      data.otherQuestion,
      _style(44, BvPalette.warmBrown),
      y,
      maxLines: 4,
    );
  }

  // Decorative voice-bar strip (a pattern, not a real recording).
  const stripY = h - StoryCardSpec.footer - 110;
  const bars = StoryCardSpec.wave;
  const barW = 18.0;
  const gap = 14.0;
  final total = bars.length * barW + (bars.length - 1) * gap;
  var x = (w - total) / 2;
  fill.color = BvPalette.marigold;
  for (final b in bars) {
    final bh = 16 + 64 * b;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, stripY - bh / 2, barW, bh),
        const Radius.circular(9),
      ),
      fill,
    );
    x += barW + gap;
  }

  // Footer: "— name · date" and the app name.
  canvas.drawRect(
    const Rect.fromLTWH(0, h - StoryCardSpec.footer, w, StoryCardSpec.footer),
    fill..color = BvPalette.deepMaroon,
  );
  final by = data.name.trim().isEmpty
      ? data.date
      : '— ${data.name.trim()} · ${data.date}';
  _text(
    canvas,
    by,
    _style(38, BvPalette.onMaroon, bold: true),
    h - StoryCardSpec.footer + 22,
    margin: 60,
    maxLines: 1,
  );
  _text(
    canvas,
    Strings.appName,
    _style(28, BvPalette.sand),
    h - StoryCardSpec.footer + 82,
    maxLines: 1,
  );
}

/// A small grown-up wingback armchair, centred on [top] (x) from its top edge.
void _paintChair(Canvas canvas, Offset top, double size) {
  final p = Paint()..color = BvPalette.marigold;
  final s = size;
  final left = top.dx - s / 2;
  final t = top.dy;
  // Back with wings.
  canvas.drawRRect(
    RRect.fromRectAndCorners(
      Rect.fromLTWH(left + s * 0.18, t, s * 0.64, s * 0.55),
      topLeft: Radius.circular(s * 0.22),
      topRight: Radius.circular(s * 0.22),
    ),
    p,
  );
  // Rolled arms.
  for (final dx in [0.0, s * 0.78]) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(left + dx, t + s * 0.32, s * 0.22, s * 0.42),
        Radius.circular(s * 0.1),
      ),
      p,
    );
  }
  // Seat.
  canvas.drawRRect(
    RRect.fromRectAndRadius(
      Rect.fromLTWH(left + s * 0.12, t + s * 0.55, s * 0.76, s * 0.2),
      Radius.circular(s * 0.05),
    ),
    p,
  );
  // Turned legs.
  for (final dx in [0.18, 0.74]) {
    canvas.drawRect(
      Rect.fromLTWH(left + s * dx, t + s * 0.75, s * 0.08, s * 0.18),
      p,
    );
  }
  // Button tufting on the back.
  final tuft = Paint()..color = BvPalette.maroonDeep;
  for (var i = 0; i < 3; i++) {
    canvas.drawCircle(
      Offset(left + s * (0.36 + 0.14 * i), t + s * 0.25),
      math.max(2, s * 0.025),
      tuft,
    );
  }
}

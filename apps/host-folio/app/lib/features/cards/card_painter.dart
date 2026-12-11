import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/hf_palette.dart';
import 'card_layouts.dart';
import 'card_ops.dart';

/// Loads and caches the bundled SVG artwork as pictures.
class CardArt {
  CardArt({AssetBundle? bundle}) : _bundle = bundle ?? rootBundle;

  final AssetBundle _bundle;
  final _pictures = <String, PictureInfo>{};
  final _svg = <String, String>{};

  static final shared = CardArt();

  Future<String> svg(String asset) async =>
      _svg[asset] ??= await _bundle.loadString(asset);

  Future<void> ensure(Iterable<String> assets) async {
    for (final a in assets) {
      if (_pictures.containsKey(a)) continue;
      _pictures[a] = await vg.loadPicture(SvgStringLoader(await svg(a)), null);
    }
  }

  PictureInfo? picture(String asset) => _pictures[asset];
}

Iterable<String> svgAssets(Iterable<CardOp> ops) =>
    ops.whereType<SvgOp>().map((o) => o.asset).toSet();

TextStyle _style(CardFont f) => switch (f) {
  CardFont.serif => const TextStyle(
    fontFamily: HfFonts.serif,
    fontWeight: FontWeight.w500,
  ),
  CardFont.serifSemi => const TextStyle(
    fontFamily: HfFonts.serif,
    fontWeight: FontWeight.w600,
  ),
  CardFont.serifItalic => const TextStyle(
    fontFamily: HfFonts.serif,
    fontWeight: FontWeight.w500,
    fontStyle: FontStyle.italic,
  ),
  CardFont.sans => const TextStyle(
    fontFamily: HfFonts.sans,
    fontWeight: FontWeight.w400,
  ),
  CardFont.sansSemi => const TextStyle(
    fontFamily: HfFonts.sans,
    fontWeight: FontWeight.w600,
  ),
};

/// Paints [ops] at [scale] pixels per millimetre.
void paintOps(Canvas canvas, List<CardOp> ops, double scale, CardArt art) {
  for (final op in ops) {
    switch (op) {
      case TextOp():
        final tp = TextPainter(
          text: TextSpan(
            text: op.text,
            style: _style(op.font).copyWith(
              fontSize: op.size * scale,
              color: op.color,
              letterSpacing: op.tracking * op.size * scale,
              height: 1.0,
              leadingDistribution: TextLeadingDistribution.proportional,
            ),
          ),
          textAlign: op.align,
          textDirection: TextDirection.ltr,
          maxLines: op.maxLines,
          ellipsis: '…',
          textScaler: TextScaler.noScaling,
        )..layout(minWidth: op.w * scale, maxWidth: op.w * scale);
        // Line top to baseline as in the PDF writer: the font ascent.
        final ascent = op.font == CardFont.sans || op.font == CardFont.sansSemi
            ? CardMetrics.sansAscent
            : CardMetrics.serifAscent;
        final baseline = tp.computeDistanceToActualBaseline(
          TextBaseline.alphabetic,
        );
        tp.paint(
          canvas,
          Offset(
            op.x * scale,
            op.y * scale + ascent * op.size * scale - baseline,
          ),
        );
      case LineOp():
        final paint = Paint()
          ..color = op.color
          ..strokeWidth = max(0.5, op.width * scale);
        final a = Offset(op.x1 * scale, op.y1 * scale);
        final b = Offset(op.x2 * scale, op.y2 * scale);
        if (!op.dashed) {
          canvas.drawLine(a, b, paint);
        } else {
          final len = (b - a).distance;
          final dir = (b - a) / len;
          const dash = 2.0, gap = 1.5; // mm
          for (var t = 0.0; t < len; t += (dash + gap) * scale) {
            final end = min(t + dash * scale, len);
            canvas.drawLine(a + dir * t, a + dir * end, paint);
          }
        }
      case RectOp():
        canvas.drawRect(
          Rect.fromLTWH(
            op.rect.left * scale,
            op.rect.top * scale,
            op.rect.width * scale,
            op.rect.height * scale,
          ),
          Paint()
            ..color = op.color
            ..style = PaintingStyle.stroke
            ..strokeWidth = max(0.5, op.width * scale),
        );
      case CircleOp():
        canvas.drawCircle(
          Offset(op.cx * scale, op.cy * scale),
          op.r * scale,
          Paint()..color = op.color,
        );
      case SvgOp():
        final pic = art.picture(op.asset);
        if (pic == null) continue;
        canvas.save();
        canvas.translate(op.rect.left * scale, op.rect.top * scale);
        canvas.scale(
          op.rect.width * scale / pic.size.width,
          op.rect.height * scale / pic.size.height,
        );
        canvas.drawPicture(pic.picture);
        canvas.restore();
    }
  }
}

class _OpsPainter extends CustomPainter {
  _OpsPainter(this.face, this.art, this.paper);

  final CardFace face;
  final CardArt art;
  final Color? paper;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / face.width;
    if (paper != null) {
      canvas.drawRect(Offset.zero & size, Paint()..color = paper!);
    }
    paintOps(canvas, face.ops, scale, art);
  }

  @override
  bool shouldRepaint(_OpsPainter old) => old.face != face || old.paper != paper;
}

/// Shows a card face (or a monogram) at the available width.
class CardFaceView extends StatefulWidget {
  const CardFaceView({
    super.key,
    required this.face,
    this.paper = true,
    this.art,
  });

  final CardFace face;
  final bool paper;
  final CardArt? art;

  @override
  State<CardFaceView> createState() => _CardFaceViewState();
}

class _CardFaceViewState extends State<CardFaceView> {
  bool _ready = false;

  CardArt get _art => widget.art ?? CardArt.shared;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(CardFaceView old) {
    super.didUpdateWidget(old);
    if (old.face != widget.face) _load();
  }

  Future<void> _load() async {
    final assets = svgAssets(widget.face.ops);
    if (assets.every((a) => _art.picture(a) != null)) {
      if (!_ready) setState(() => _ready = true);
      return;
    }
    await _art.ensure(assets);
    if (mounted) setState(() => _ready = true);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.face.label,
      image: true,
      child: ExcludeSemantics(
        child: AspectRatio(
          aspectRatio: widget.face.width / widget.face.height,
          child: CustomPaint(
            painter: _OpsPainter(
              widget.face,
              _art,
              widget.paper ? cardPaper : null,
            ),
            child: _ready ? null : const SizedBox.expand(),
          ),
        ),
      ),
    );
  }
}

/// A monogram alone (Welcome and Monogram screens), square.
CardFace monogramFace(String initials, String style, {Color? ink}) => CardFace(
  40,
  40,
  monogramOps(
    initials,
    style,
    const Rect.fromLTWH(0, 0, 40, 40),
    ink: ink ?? HfColors.navy,
  ),
  label: initials,
);

/// Renders a face to PNG bytes at [pxPerMm] (12 px/mm ≈ 300 dpi).
Future<Uint8List> renderFacePng(
  CardFace face, {
  double pxPerMm = 12,
  CardArt? art,
}) async {
  final a = art ?? CardArt.shared;
  await a.ensure(svgAssets(face.ops));
  final w = (face.width * pxPerMm).round();
  final h = (face.height * pxPerMm).round();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);
  canvas.drawRect(
    Rect.fromLTWH(0, 0, w.toDouble(), h.toDouble()),
    Paint()..color = cardPaper,
  );
  paintOps(canvas, face.ops, pxPerMm, a);
  final image = await recorder.endRecording().toImage(w, h);
  final data = await image.toByteData(format: ui.ImageByteFormat.png);
  image.dispose();
  return data!.buffer.asUint8List();
}

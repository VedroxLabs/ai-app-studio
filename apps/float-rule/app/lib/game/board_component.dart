import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/painting.dart';

import 'float_rule_game.dart';
import 'logic/row_rules.dart';
import 'puzzle_state.dart';
import 'stitch_palette.dart';

/// Draws the chart and the per-row clue chips, and turns taps into stitch
/// changes.
///
/// Performance: everything that depends on the layout (rects, text, paths,
/// paints) is built in [onGameResize]; [render] only transforms the canvas
/// and draws prebuilt objects, so it allocates nothing per frame.
class BoardComponent extends PositionComponent
    with TapCallbacks, HasGameReference<FloatRuleGame> {
  BoardComponent() : super(priority: 0);

  // Clue column width, in stitches.
  static const double _clueColumns = 2.6;
  static const double _padding = 12;
  static const double _maxCell = 56;

  // Compact layout, used when the wide clue chips would shrink stitches
  // below [_wideMinCell]: a narrow fixed clue column (number only, a tick
  // once the row is right) and thin margins. Keeps 12-stitch rows at
  // >= 24 dp on a 320 dp phone.
  static const double _wideMinCell = 30;
  static const double _compactPadding = 2;
  static const double _compactClue = 24;
  static const double _compactGap = 2;

  bool _compact = false;

  double _cell = 0;
  double _ox = 0;
  double _oy = 0;

  // Unit-space shapes (one stitch = 1 × 1), scaled by the canvas.
  static final RRect _unitCell = RRect.fromLTRBR(
    0.06,
    0.06,
    0.94,
    0.94,
    const Radius.circular(0.14),
  );
  static final Rect _unitFull = const Rect.fromLTWH(0, 0, 1, 1);
  static final Path _vStitch = Path()
    ..moveTo(0.47, 0.93)
    ..quadraticBezierTo(0.04, 0.62, 0.10, 0.08)
    ..quadraticBezierTo(0.44, 0.30, 0.47, 0.93)
    ..close()
    ..moveTo(0.53, 0.93)
    ..quadraticBezierTo(0.96, 0.62, 0.90, 0.08)
    ..quadraticBezierTo(0.56, 0.30, 0.53, 0.93)
    ..close();
  static final Path _pin = Path()
    ..moveTo(0.06, 0.06)
    ..lineTo(0.40, 0.06)
    ..lineTo(0.06, 0.40)
    ..close();
  static final Path _tick = Path()
    ..moveTo(0.15, 0.55)
    ..lineTo(0.40, 0.78)
    ..lineTo(0.85, 0.25);
  static final Path _cross = Path()
    ..moveTo(0.22, 0.22)
    ..lineTo(0.78, 0.78)
    ..moveTo(0.78, 0.22)
    ..lineTo(0.22, 0.78);
  static const Offset _unitCentre = Offset(0.5, 0.5);

  // Paints, coloured once from the palette.
  final Paint _emptyFill = Paint();
  final Paint _emptyStroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.05;
  final Paint _mainFill = Paint();
  final Paint _mainStroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.05;
  final Paint _mainShade = Paint();
  final Paint _contrastFill = Paint();
  final Paint _contrastStroke = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = 0.05;
  final Paint _contrastShade = Paint();
  final Paint _marker = Paint();
  final Paint _pinPaint = Paint()..color = StitchPalette.rust;
  final Paint _hintPinPaint = Paint()..color = StitchPalette.valid;
  final Paint _chipOpen = Paint()..color = StitchPalette.chip;
  final Paint _chipValid = Paint()..color = StitchPalette.valid;
  final Paint _chipBroken = Paint()..color = StitchPalette.broken;
  final Paint _rowValid = Paint()
    ..color = StitchPalette.valid
    ..style = PaintingStyle.stroke;
  final Paint _rowBroken = Paint()
    ..color = StitchPalette.broken
    ..style = PaintingStyle.stroke;
  final Paint _iconStroke = Paint()
    ..color = const Color(0xFFFFFFFF)
    ..style = PaintingStyle.stroke
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round
    ..strokeWidth = 0.16;

  // Per-row layout.
  final List<RRect> _rowOutline = [];
  final List<RRect> _chip = [];
  final List<Rect> _swatch = [];
  final List<Offset> _swatchCentre = [];
  final List<Offset> _iconAt = [];
  final List<TextPainter> _clueDark = [];
  final List<TextPainter> _clueLight = [];
  final List<Offset> _clueAt = [];

  /// Stitch size in logical pixels (tests and layout checks).
  double get cellSize => _cell;

  /// True when the narrow clue column is in use.
  bool get compact => _compact;

  @override
  Future<void> onLoad() async {
    final p = game.palette;
    _emptyFill.color = p.empty;
    _emptyStroke.color = p.emptyBorder;
    _mainFill.color = p.main;
    _mainStroke.color = p.mainBorder;
    _mainShade.color = p.mainShade;
    _contrastFill.color = p.contrast;
    _contrastStroke.color = p.contrastBorder;
    _contrastShade.color = p.contrastShade;
    _marker.color = p.marker;
  }

  @override
  void onGameResize(Vector2 size) {
    super.onGameResize(size);
    this.size.setFrom(size);
    _layout(size.x, size.y);
  }

  void _layout(double width, double height) {
    final puzzle = game.puzzle;
    final n = puzzle.stitches;
    var cell = (width - 2 * _padding) / (n + _clueColumns);
    var pad = _padding;
    _compact = cell < _wideMinCell;
    if (_compact) {
      pad = _compactPadding;
      cell = (width - 2 * pad - _compactClue - _compactGap) / n;
    }
    final byHeight = (height - 2 * pad) / puzzle.rows;
    if (byHeight < cell) cell = byHeight;
    if (cell > _maxCell) cell = _maxCell;
    if (cell < 1) cell = 1;
    _cell = cell;
    final total = _compact
        ? cell * n + _compactGap + _compactClue
        : cell * (n + _clueColumns);
    _ox = (width - total) / 2;
    _oy = (height - cell * puzzle.rows) / 2;

    for (final t in _clueDark) {
      t.dispose();
    }
    for (final t in _clueLight) {
      t.dispose();
    }
    _rowOutline.clear();
    _chip.clear();
    _swatch.clear();
    _swatchCentre.clear();
    _iconAt.clear();
    _clueDark.clear();
    _clueLight.clear();
    _clueAt.clear();
    final gridWidth = puzzle.stitches * cell;
    for (var r = 0; r < puzzle.rows; r++) {
      final y = _oy + r * cell;
      _rowOutline.add(
        RRect.fromLTRBR(
          _ox + cell * 0.02,
          y + cell * 0.02,
          _ox + gridWidth - cell * 0.02,
          y + cell * 0.98,
          Radius.circular(cell * 0.16),
        ),
      );
      final chipLeft = _compact
          ? _ox + gridWidth + _compactGap
          : _ox + gridWidth + cell * 0.25;
      final chipWidth = _compact ? _compactClue : cell * 2.3;
      final chip = RRect.fromLTRBR(
        chipLeft,
        y + cell * 0.12,
        chipLeft + chipWidth,
        y + cell * 0.88,
        Radius.circular(_compact ? cell * 0.2 : cell * 0.38),
      );
      _chip.add(chip);
      _swatch.add(
        Rect.fromLTWH(
          chipLeft + cell * 0.22,
          y + cell * 0.32,
          cell * 0.36,
          cell * 0.36,
        ),
      );
      _swatchCentre.add(_swatch.last.center);
      _iconAt.add(
        _compact
            ? Offset(chipLeft + (chipWidth - cell * 0.46) / 2, y + cell * 0.27)
            : Offset(chipLeft + cell * 1.68, y + cell * 0.27),
      );
      final clue = '${puzzle.specs[r].contrast}';
      final dark = TextPainter(
        text: TextSpan(
          text: clue,
          style: TextStyle(
            color: game.palette.clueText,
            fontSize: cell * 0.46,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      final light = TextPainter(
        text: TextSpan(
          text: clue,
          style: TextStyle(
            color: const Color(0xFFFFFFFF),
            fontSize: cell * 0.46,
            fontWeight: FontWeight.w700,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      _clueDark.add(dark);
      _clueLight.add(light);
      _clueAt.add(
        Offset(
          _compact
              ? chipLeft + (chipWidth - dark.width) / 2
              : chipLeft + cell * 0.7,
          y + (cell - dark.height) / 2,
        ),
      );
    }
    _rowValid.strokeWidth = cell * 0.08;
    _rowBroken.strokeWidth = cell * 0.08;
  }

  @override
  void render(Canvas canvas) {
    final puzzle = game.puzzle;
    if (_cell <= 0 || _clueAt.length != puzzle.rows) return;
    final reveal = game.reveal;
    final solved = puzzle.solved;
    for (var r = 0; r < puzzle.rows; r++) {
      // Rows knit up from the bottom, like a real chart.
      final fromBottom = puzzle.rows - 1 - r;
      var p = reveal * 1.6 - fromBottom / puzzle.rows * 0.6;
      if (p < 0) p = 0;
      if (p > 1) p = 1;
      final y = _oy + r * _cell;
      final row = puzzle.cells[r];
      final locks = puzzle.locked[r];
      for (var c = 0; c < puzzle.stitches; c++) {
        _drawStitch(canvas, _ox + c * _cell, y, row[c], locks[c], p);
      }
      final state = puzzle.rowStates[r];
      if (!solved && state == RowState.valid) {
        canvas.drawRRect(_rowOutline[r], _rowValid);
      } else if (state == RowState.broken) {
        canvas.drawRRect(_rowOutline[r], _rowBroken);
      }
      _drawClue(canvas, r, state);
    }
  }

  void _drawStitch(
    Canvas canvas,
    double x,
    double y,
    int value,
    int lock,
    double p,
  ) {
    canvas.save();
    canvas.translate(x, y);
    canvas.scale(_cell);
    final Paint fill;
    final Paint stroke;
    final Paint shade;
    if (value == contrastStitch) {
      fill = _contrastFill;
      stroke = _contrastStroke;
      shade = _contrastShade;
    } else if (value == mainStitch) {
      fill = _mainFill;
      stroke = _mainStroke;
      shade = _mainShade;
    } else {
      fill = _emptyFill;
      stroke = _emptyStroke;
      shade = _emptyFill;
    }
    if (p <= 0) {
      canvas.drawRRect(_unitCell, fill);
      canvas.drawRRect(_unitCell, stroke);
      if (lock == lockAnchor) {
        canvas.drawPath(_pin, _pinPaint);
      } else if (lock == lockHint) {
        canvas.drawPath(_pin, _hintPinPaint);
      }
    } else {
      // Morph: the square grows to fill its gap, then a V stitch rises.
      canvas.drawRect(_unitFull, fill);
      canvas.save();
      canvas.translate(0.5, 0.5);
      canvas.scale(p);
      canvas.translate(-0.5, -0.5);
      canvas.drawPath(_vStitch, shade);
      canvas.restore();
    }
    if (value == contrastStitch && game.palette.markContrast) {
      canvas.drawCircle(_unitCentre, 0.12, _marker);
    }
    canvas.restore();
  }

  void _drawClue(Canvas canvas, int r, RowState state) {
    final Paint chipPaint;
    final TextPainter text;
    switch (state) {
      case RowState.valid:
        chipPaint = _chipValid;
        text = _clueLight[r];
      case RowState.broken:
        chipPaint = _chipBroken;
        text = _clueLight[r];
      case RowState.open:
        chipPaint = _chipOpen;
        text = _clueDark[r];
    }
    canvas.drawRRect(_chip[r], chipPaint);
    if (_compact) {
      // Number only; a right row shows a tick instead (shape, not colour).
      if (state != RowState.valid) {
        text.paint(canvas, _clueAt[r]);
        return;
      }
    } else {
      // Swatch: "this many contrast stitches".
      canvas.drawRect(_swatch[r], _contrastFill);
      if (game.palette.markContrast) {
        canvas.drawCircle(_swatchCentre[r], _cell * 0.06, _marker);
      }
      text.paint(canvas, _clueAt[r]);
      if (state == RowState.open) return;
    }
    canvas.save();
    final at = _iconAt[r];
    canvas.translate(at.dx, at.dy);
    canvas.scale(_cell * 0.46);
    canvas.drawPath(state == RowState.valid ? _tick : _cross, _iconStroke);
    canvas.restore();
  }

  /// Stitch under a point in board coordinates, or null.
  (int, int)? stitchAt(double x, double y) {
    if (_cell <= 0) return null;
    final c = ((x - _ox) / _cell).floor();
    final r = ((y - _oy) / _cell).floor();
    if (r < 0 || r >= game.puzzle.rows) return null;
    if (c < 0 || c >= game.puzzle.stitches) return null;
    return (r, c);
  }

  /// Centre of a stitch in board coordinates (tests).
  Vector2 stitchCentre(int row, int col) =>
      Vector2(_ox + (col + 0.5) * _cell, _oy + (row + 0.5) * _cell);

  @override
  void onTapDown(TapDownEvent event) {
    final hit = stitchAt(event.localPosition.x, event.localPosition.y);
    if (hit == null) return;
    game.tapStitch(hit.$1, hit.$2);
  }

  @override
  void onRemove() {
    for (final t in _clueDark) {
      t.dispose();
    }
    for (final t in _clueLight) {
      t.dispose();
    }
    super.onRemove();
  }
}

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';

import 'board_component.dart';
import 'logic/level_data.dart';
import 'puzzle_state.dart';
import 'stitch_palette.dart';

/// The play field: one chart, tapped stitch by stitch. When every row is
/// valid the chart morphs into knitted V-stitches (the reveal).
///
/// Flutter widgets around the game (HUD, buttons, overlays) listen to
/// [changes]. No ads are ever shown from here.
class FloatRuleGame extends FlameGame {
  FloatRuleGame({
    required this.level,
    this.palette = StitchPalette.standard,
    this.onStitch,
    this.onSolved,
    this.onRevealed,
    String? savedWork,
  }) : puzzle = PuzzleState(level) {
    puzzle.restore(savedWork);
  }

  final LevelData level;
  final PuzzleState puzzle;
  final StitchPalette palette;

  /// After every player move (tap, undo, hint, restart).
  final VoidCallback? onStitch;

  /// Once, when the last row becomes valid.
  final VoidCallback? onSolved;

  /// Once, when the reveal animation has finished.
  final VoidCallback? onRevealed;

  /// Bumped after every change, for the Flutter HUD.
  final ValueNotifier<int> changes = ValueNotifier<int>(0);

  static const double revealSeconds = 1.8;

  /// Reveal progress, 0 (flat chart) to 1 (knitted motif).
  double reveal = 0;
  bool _revealing = false;
  bool _solvedReported = false;
  bool _revealReported = false;

  /// Frames updated so far (tests check the loop runs).
  int ticks = 0;

  late final BoardComponent board;

  bool get revealDone => _revealReported;

  @override
  Color backgroundColor() => palette.page;

  @override
  Future<void> onLoad() async {
    board = BoardComponent();
    await add(board);
    if (puzzle.solved) _startReveal();
  }

  @override
  void update(double dt) {
    super.update(dt);
    ticks++;
    if (_revealing) {
      reveal += dt / revealSeconds;
      if (reveal >= 1) {
        reveal = 1;
        _revealing = false;
        if (!_revealReported) {
          _revealReported = true;
          onRevealed?.call();
        }
      }
    }
  }

  /// Player tapped stitch ([row], [col]).
  void tapStitch(int row, int col) {
    if (!puzzle.tap(row, col)) return;
    _afterMove();
  }

  void undo() {
    if (puzzle.undo()) _afterMove();
  }

  void restart() {
    if (puzzle.solved) return;
    puzzle.restart();
    _afterMove();
  }

  /// Reveals one stitch. Returns false if there was nothing to reveal.
  bool useHint() {
    if (puzzle.hint() == null) return false;
    _afterMove();
    return true;
  }

  void _afterMove() {
    changes.value++;
    onStitch?.call();
    if (puzzle.solved) _startReveal();
  }

  void _startReveal() {
    if (_solvedReported) return;
    _solvedReported = true;
    _revealing = true;
    changes.value++;
    onSolved?.call();
  }
}

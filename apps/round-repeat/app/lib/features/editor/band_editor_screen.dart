import 'dart:math' as math;

import 'package:flutter/gestures.dart' show DragStartBehavior;

import 'package:material_ui/material_ui.dart';

import '../../engine/band.dart';
import '../../engine/limits.dart';
import '../../strings.dart';
import '../common/name_dialog.dart';

enum EditorTool { pencil, fill }

enum EditorMode { draw, move }

/// Smallest grid cell, in dp (spec: cells ≥ 24 dp).
const double minCellSize = 24;
const double maxCellSize = 44;

/// Band editor. Draw mode: tap and drag paint. Move mode: drag pans.
/// Never shows an ad.
class BandEditorScreen extends StatefulWidget {
  const BandEditorScreen({
    super.key,
    required this.band,
    required this.colours,
    required this.onChanged,
  });

  final Band band;
  final List<Color> colours;

  /// Called with every committed change (stroke end, tool, undo, rename).
  final ValueChanged<Band> onChanged;

  @override
  State<BandEditorScreen> createState() => _BandEditorScreenState();
}

class _BandEditorScreenState extends State<BandEditorScreen> {
  late Band _band = widget.band;
  late Band _committed = widget.band;
  final List<Band> _history = [];
  EditorTool _tool = EditorTool.pencil;
  EditorMode _mode = EditorMode.draw;
  int _colour = 1;
  int? _strokeColour;
  (int, int)? _lastCell;
  Offset? _lastPoint;
  double _cell = minCellSize;

  /// Undo steps available (tests read this through the Undo button).
  int get undoDepth => _history.length;

  void _commit() {
    if (_band == _committed) return;
    _history.add(_committed);
    if (_history.length > maxUndo) _history.removeAt(0);
    _committed = _band;
    widget.onChanged(_band);
  }

  void _applyTool(Band Function(Band) op) {
    setState(() => _band = op(_band));
    _commit();
  }

  void _undo() {
    if (_history.isEmpty) return;
    setState(() {
      _band = _history.removeLast();
      _committed = _band;
    });
    widget.onChanged(_band);
  }

  (int, int)? _cellAt(Offset p) {
    final x = (p.dx / _cell).floor();
    final y = (p.dy / _cell).floor();
    return _band.inBounds(x, y) ? (x, y) : null;
  }

  void _strokeStart(Offset p) {
    final c = _cellAt(p);
    if (c == null) return;
    // Starting on a cell that already has the colour erases for this stroke.
    _strokeColour = _band.cell(c.$1, c.$2) == _colour ? 0 : _colour;
    _lastPoint = p;
    _paintCells([c]);
  }

  /// Paints every cell between the last point and [p], so a fast stroke
  /// never skips cells.
  void _strokeMove(Offset p) {
    final last = _lastPoint;
    if (_strokeColour == null || last == null) return;
    final steps = ((p - last).distance / (_cell / 2)).ceil().clamp(1, 400);
    final cells = <(int, int)>[];
    for (var i = 1; i <= steps; i++) {
      final c = _cellAt(Offset.lerp(last, p, i / steps)!);
      if (c != null && c != _lastCell && !cells.contains(c)) cells.add(c);
    }
    _lastPoint = p;
    if (cells.isNotEmpty) _paintCells(cells);
  }

  void _paintCells(List<(int, int)> cells) {
    _lastCell = cells.last;
    var b = _band;
    for (final c in cells) {
      b = b.withCell(c.$1, c.$2, _strokeColour!);
    }
    if (!identical(b, _band)) setState(() => _band = b);
  }

  void _strokeEnd() {
    _strokeColour = null;
    _lastCell = null;
    _lastPoint = null;
    _commit();
  }

  void _tap(Offset p) {
    final c = _cellAt(p);
    if (c == null) return;
    if (_tool == EditorTool.fill) {
      _applyTool((b) => b.filled(c.$1, c.$2, _colour));
      return;
    }
    _strokeStart(p);
    _strokeEnd();
  }

  Future<void> _rename() async {
    final name = await askName(
      context,
      title: Strings.renameBand,
      initial: _band.name,
    );
    if (name != null) _applyTool((b) => b.copyWith(name: name));
  }

  @override
  Widget build(BuildContext context) {
    final draw = _mode == EditorMode.draw;
    final physics = draw
        ? const NeverScrollableScrollPhysics()
        : const ClampingScrollPhysics();
    return Scaffold(
      appBar: AppBar(
        title: Text(_band.name, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            key: const Key('editor-undo'),
            tooltip: Strings.undo,
            icon: const Icon(Icons.undo),
            onPressed: _history.isEmpty ? null : _undo,
          ),
          IconButton(
            tooltip: Strings.renameBand,
            icon: const Icon(Icons.drive_file_rename_outline),
            onPressed: _rename,
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, box) {
            _cell = math.max(
              minCellSize,
              math.min(maxCellSize, (box.maxWidth - 16) / _band.width),
            );
            final grid = Size(_cell * _band.width, _cell * _band.rows);
            return Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    key: const Key('grid-scroll-v'),
                    physics: physics,
                    child: SingleChildScrollView(
                      key: const Key('grid-scroll-h'),
                      scrollDirection: Axis.horizontal,
                      physics: physics,
                      padding: const EdgeInsets.all(8),
                      child: GestureDetector(
                        key: const Key('band-grid'),
                        // The stroke starts where the finger lands.
                        dragStartBehavior: DragStartBehavior.down,
                        onTapUp: draw ? (d) => _tap(d.localPosition) : null,
                        onPanStart: draw && _tool == EditorTool.pencil
                            ? (d) => _strokeStart(d.localPosition)
                            : null,
                        onPanUpdate: draw && _tool == EditorTool.pencil
                            ? (d) => _strokeMove(d.localPosition)
                            : null,
                        onPanEnd: draw && _tool == EditorTool.pencil
                            ? (_) => _strokeEnd()
                            : null,
                        child: RepaintBoundary(
                          child: CustomPaint(
                            size: grid,
                            painter: GridPainter(
                              band: _band,
                              colours: widget.colours,
                              cell: _cell,
                              lineColour: Theme.of(context).colorScheme.outline,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ConstrainedBox(
                  constraints: BoxConstraints(maxHeight: box.maxHeight * 0.5),
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
                    child: _tools(context),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _tools(BuildContext context) {
    final b = _band;
    Widget tool(
      String key,
      IconData icon,
      String tip,
      VoidCallback? onPressed, {
      bool selected = false,
    }) => IconButton(
      key: Key(key),
      tooltip: tip,
      isSelected: selected,
      icon: Icon(icon),
      onPressed: onPressed,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 4,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            SegmentedButton<EditorMode>(
              key: const Key('mode'),
              showSelectedIcon: false,
              segments: const [
                ButtonSegment(
                  value: EditorMode.draw,
                  icon: Icon(Icons.brush_outlined),
                  label: Text(Strings.modeDraw),
                ),
                ButtonSegment(
                  value: EditorMode.move,
                  icon: Icon(Icons.pan_tool_outlined),
                  label: Text(Strings.modeMove),
                ),
              ],
              selected: {_mode},
              onSelectionChanged: (s) => setState(() => _mode = s.first),
            ),
            Text(
              Strings.bandSize(b.width, b.rows),
              key: const Key('band-size'),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Wrap(
          children: [
            tool(
              'tool-pencil',
              Icons.edit_outlined,
              Strings.toolPencil,
              () => setState(() => _tool = EditorTool.pencil),
              selected: _tool == EditorTool.pencil,
            ),
            tool(
              'tool-fill',
              Icons.format_color_fill,
              Strings.toolFill,
              () => setState(() => _tool = EditorTool.fill),
              selected: _tool == EditorTool.fill,
            ),
            tool(
              'tool-mirror',
              Icons.flip,
              Strings.toolMirror,
              () => _applyTool((b) => b.mirrored()),
            ),
            tool(
              'tool-flip',
              Icons.swap_vert,
              Strings.toolFlip,
              () => _applyTool((b) => b.flipped()),
            ),
            tool(
              'tool-shift-left',
              Icons.keyboard_double_arrow_left,
              Strings.toolShiftLeft,
              () => _applyTool((b) => b.shifted(-1)),
            ),
            tool(
              'tool-shift-right',
              Icons.keyboard_double_arrow_right,
              Strings.toolShiftRight,
              () => _applyTool((b) => b.shifted(1)),
            ),
            tool(
              'tool-add-column',
              Icons.view_column_outlined,
              Strings.toolAddColumn,
              b.canAddColumn
                  ? () => _applyTool((b) => b.withColumnAdded())
                  : null,
            ),
            tool(
              'tool-remove-column',
              Icons.remove_circle_outline,
              Strings.toolRemoveColumn,
              b.canRemoveColumn
                  ? () => _applyTool((b) => b.withColumnRemoved())
                  : null,
            ),
            tool(
              'tool-add-row',
              Icons.table_rows_outlined,
              Strings.toolAddRow,
              b.canAddRow ? () => _applyTool((b) => b.withRowAdded()) : null,
            ),
            tool(
              'tool-remove-row',
              Icons.horizontal_rule,
              Strings.toolRemoveRow,
              b.canRemoveRow
                  ? () => _applyTool((b) => b.withRowRemoved())
                  : null,
            ),
          ],
        ),
        if (!b.canAddColumn || !b.canAddRow)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Text(
              Strings.bandSizeLimit,
              key: const Key('band-limit'),
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 4,
          children: [
            for (var i = 0; i < widget.colours.length; i++)
              _Swatch(
                key: Key('colour-$i'),
                colour: widget.colours[i],
                selected: i == _colour,
                label: Strings.colourLabel(i),
                onTap: () => setState(() => _colour = i),
              ),
          ],
        ),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    super.key,
    required this.colour,
    required this.selected,
    required this.label,
    required this.onTap,
  });

  final Color colour;
  final bool selected;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkResponse(
        onTap: onTap,
        radius: 28,
        child: SizedBox.square(
          dimension: 48,
          child: Center(
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colour,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? scheme.primary : scheme.outline,
                  width: selected ? 4 : 1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Paints the band grid: cells, thin lines, and a heavier frame.
class GridPainter extends CustomPainter {
  GridPainter({
    required this.band,
    required this.colours,
    required this.cell,
    required this.lineColour,
  });

  final Band band;
  final List<Color> colours;
  final double cell;
  final Color lineColour;

  @override
  void paint(Canvas canvas, Size size) {
    final paints = [for (final c in colours) Paint()..color = c];
    canvas.drawRect(Offset.zero & size, paints[0]);
    for (var y = 0; y < band.rows; y++) {
      for (var x = 0; x < band.width; x++) {
        final c = band.cell(x, y);
        if (c == 0) continue;
        canvas.drawRect(
          Rect.fromLTWH(x * cell, y * cell, cell, cell),
          paints[c.clamp(0, paints.length - 1)],
        );
      }
    }
    final line = Paint()
      ..color = lineColour.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    for (var x = 1; x < band.width; x++) {
      canvas.drawLine(Offset(x * cell, 0), Offset(x * cell, size.height), line);
    }
    for (var y = 1; y < band.rows; y++) {
      canvas.drawLine(Offset(0, y * cell), Offset(size.width, y * cell), line);
    }
    canvas.drawRect(
      (Offset.zero & size).deflate(1),
      Paint()
        ..color = lineColour
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
  }

  @override
  bool shouldRepaint(GridPainter old) =>
      old.band != band || old.cell != cell || old.colours != colours;
}

import 'dart:math';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../app/strings.dart';
import '../../theme/hf_palette.dart';
import '../common/widgets.dart';
import '../data/folio_controller.dart';
import '../data/models.dart';
import '../seating/seating.dart';

/// Moves [guestId] to [seat] (or off the table when [seat] is null),
/// swapping with whoever sat there.
Map<int, String> moveGuest(Map<int, String> seats, String guestId, int? seat) {
  final next = Map.of(seats);
  int? from;
  for (final e in seats.entries) {
    if (e.value == guestId) from = e.key;
  }
  if (from != null) next.remove(from);
  if (seat == null) return next;
  final other = seats[seat];
  if (other != null && other != guestId && from != null) next[from] = other;
  next[seat] = guestId;
  return next;
}

/// Screen 5: seating.
class TableScreen extends StatelessWidget {
  const TableScreen({super.key, required this.dinnerId});

  final String dinnerId;

  Future<void> _save(FolioController c, Dinner d, Map<int, String> seats) {
    HapticFeedback.lightImpact();
    return c.saveDinner(d.copyWith(seats: seats));
  }

  Future<void> _setShape(FolioController c, Dinner d, TableShape shape) {
    final count = d.seatCount.clamp(shape.minSeats, shape.maxSeats);
    return c.saveDinner(
      d.copyWith(
        shape: shape,
        seatCount: count,
        seats: Map.of(d.seats)..removeWhere((s, _) => s >= count),
      ),
    );
  }

  Future<void> _setCount(FolioController c, Dinner d, int count) =>
      c.saveDinner(
        d.copyWith(
          seatCount: count,
          seats: Map.of(d.seats)..removeWhere((s, _) => s >= count),
        ),
      );

  Future<void> _pickForSeat(
    BuildContext context,
    FolioController c,
    Dinner d,
    int seat,
  ) async {
    final choice = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            title: const Text(Strings.emptySeat),
            onTap: () => Navigator.pop(context, ''),
          ),
          for (final g in d.guestIds)
            if (c.folio.guests[g] != null)
              ListTile(
                title: Text(c.folio.guests[g]!.name),
                onTap: () => Navigator.pop(context, g),
              ),
        ],
      ),
    );
    if (choice == null) return;
    if (choice.isEmpty) {
      await _save(c, d, Map.of(d.seats)..remove(seat));
    } else {
      await _save(c, d, moveGuest(d.seats, choice, seat));
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = FolioScope.of(context);
    final d = c.folio.dinners[dinnerId];
    if (d == null) return const Scaffold();
    final hints = satTogetherHints(c.folio, d);
    final unseated = [
      for (final g in d.guestIds)
        if (!d.seats.containsValue(g) && c.folio.guests[g] != null) g,
    ];
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text(Strings.tableTitle)),
      body: d.guestIds.isEmpty
          ? const Center(
              child: EmptyState(glyph: 'table', text: Strings.noGuestsForTable),
            )
          : ListView(
              padding: const EdgeInsets.all(HfSpace.m),
              children: [
                SegmentedButton<TableShape>(
                  segments: const [
                    ButtonSegment(
                      value: TableShape.round,
                      label: Text(Strings.shapeRound),
                    ),
                    ButtonSegment(
                      value: TableShape.long,
                      label: Text(Strings.shapeLong),
                    ),
                  ],
                  selected: {d.shape},
                  onSelectionChanged: (s) => _setShape(c, d, s.first),
                ),
                const SizedBox(height: HfSpace.s),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${Strings.seatsLabel}: ${d.seatCount}',
                        style: text.titleMedium,
                      ),
                    ),
                    IconButton(
                      tooltip: '−',
                      icon: const Icon(Icons.remove),
                      onPressed: d.seatCount > d.shape.minSeats
                          ? () => _setCount(c, d, d.seatCount - 1)
                          : null,
                    ),
                    IconButton(
                      tooltip: '+',
                      icon: const Icon(Icons.add),
                      onPressed: d.seatCount < d.shape.maxSeats
                          ? () => _setCount(c, d, d.seatCount + 1)
                          : null,
                    ),
                  ],
                ),
                const SizedBox(height: HfSpace.s),
                LayoutBuilder(
                  builder: (context, box) => _TableView(
                    dinner: d,
                    width: box.maxWidth,
                    hints: hints,
                    onDrop: (guest, seat) =>
                        _save(c, d, moveGuest(d.seats, guest, seat)),
                    onTapSeat: (seat) => _pickForSeat(context, c, d, seat),
                  ),
                ),
                const SizedBox(height: HfSpace.s),
                for (final h in hints)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 2),
                    child: Text(
                      Strings.satTogetherPair(
                        c.folio.guests[h.guestA]?.shortName ?? '',
                        c.folio.guests[h.guestB]?.shortName ?? '',
                        Strings.dateShort(h.date),
                      ),
                      style: text.bodyMedium?.copyWith(
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                const SectionLabel(Strings.unseated),
                DragTarget<String>(
                  onAcceptWithDetails: (det) =>
                      _save(c, d, moveGuest(d.seats, det.data, null)),
                  builder: (context, candidates, _) => Container(
                    constraints: const BoxConstraints(minHeight: 56),
                    padding: const EdgeInsets.all(HfSpace.s),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(HfSpace.radius),
                      border: Border.all(
                        color: candidates.isEmpty
                            ? Theme.of(context).colorScheme.outlineVariant
                            : Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    child: unseated.isEmpty
                        ? const Text(Strings.allSeated)
                        : Wrap(
                            spacing: HfSpace.s,
                            runSpacing: HfSpace.s,
                            children: [
                              for (final g in unseated)
                                _GuestDraggable(
                                  guestId: g,
                                  name: c.folio.guests[g]!.name,
                                  child: Chip(
                                    label: Text(c.folio.guests[g]!.name),
                                  ),
                                ),
                            ],
                          ),
                  ),
                ),
                if (unseated.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: HfSpace.xs),
                    child: Text(Strings.dragHint, style: text.bodySmall),
                  ),
                const SizedBox(height: HfSpace.m),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        icon: const Icon(Icons.shuffle),
                        label: const Text(Strings.mixItUp),
                        onPressed: () async {
                          await _save(c, d, mixItUp(c.folio, d));
                          if (context.mounted) {
                            showMessage(context, Strings.mixItUpDone);
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: HfSpace.m),
                    Expanded(
                      child: OutlinedButton(
                        onPressed: d.seats.isEmpty
                            ? null
                            : () => _save(c, d, const {}),
                        child: const Text(Strings.clearSeats),
                      ),
                    ),
                  ],
                ),
              ],
            ),
    );
  }
}

class _GuestDraggable extends StatelessWidget {
  const _GuestDraggable({
    required this.guestId,
    required this.name,
    required this.child,
  });

  final String guestId;
  final String name;
  final Widget child;

  @override
  Widget build(BuildContext context) => Draggable<String>(
    data: guestId,
    onDragStarted: HapticFeedback.selectionClick,
    feedback: Material(
      color: Colors.transparent,
      child: Chip(label: Text(name)),
    ),
    childWhenDragging: Opacity(opacity: 0.35, child: child),
    child: child,
  );
}

class _TableView extends StatelessWidget {
  const _TableView({
    required this.dinner,
    required this.width,
    required this.hints,
    required this.onDrop,
    required this.onTapSeat,
  });

  final Dinner dinner;
  final double width;
  final List<SatTogetherHint> hints;
  final void Function(String guest, int seat) onDrop;
  final void Function(int seat) onTapSeat;

  /// Seat centres and the seat diameter.
  (List<Offset>, double, double) _layout() {
    final n = dinner.seatCount;
    if (dinner.shape == TableShape.round) {
      final seat = min(64.0, max(40.0, 2 * pi * (width / 2 - 36) / n * 0.8));
      final r = width / 2 - seat / 2 - 4;
      final h = width;
      return (
        [
          for (var i = 0; i < n; i++)
            Offset(
              width / 2 + r * sin(2 * pi * i / n),
              h / 2 - r * cos(2 * pi * i / n),
            ),
        ],
        seat,
        h,
      );
    }
    final geo = TableGeometry(TableShape.long, n);
    final cols = geo.topCount;
    final seat = min(64.0, (width - 8) / cols - 4);
    final h = seat * 2 + 72;
    return (
      [
        for (var i = 0; i < n; i++)
          () {
            final (row, col) = geo.longPosition(i);
            final x = 4 + (col + 0.5) * (width - 8) / cols;
            return Offset(x, row == 0 ? seat / 2 + 2 : h - seat / 2 - 2);
          }(),
      ],
      seat,
      h,
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = FolioScope.of(context);
    final (centres, seat, height) = _layout();
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: width,
      height: height,
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _TablePainter(
                dinner.shape,
                centres,
                seat,
                hints,
                scheme.surfaceContainerHigh,
                scheme.outline,
                scheme.secondary,
              ),
            ),
          ),
          for (var i = 0; i < dinner.seatCount; i++)
            Positioned(
              left: centres[i].dx - seat / 2,
              top: centres[i].dy - seat / 2,
              width: seat,
              height: seat,
              child: _Seat(
                index: i,
                guestId: dinner.seats[i],
                name: c.folio.guests[dinner.seats[i]]?.name,
                onDrop: (g) => onDrop(g, i),
                onTap: () => onTapSeat(i),
              ),
            ),
        ],
      ),
    );
  }
}

class _Seat extends StatelessWidget {
  const _Seat({
    required this.index,
    required this.guestId,
    required this.name,
    required this.onDrop,
    required this.onTap,
  });

  final int index;
  final String? guestId;
  final String? name;
  final void Function(String) onDrop;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final label = name == null
        ? '${Strings.seatLabel(index + 1)}, ${Strings.emptySeat}'
        : Strings.seatWith(index + 1, name!);
    return DragTarget<String>(
      onAcceptWithDetails: (d) => onDrop(d.data),
      builder: (context, candidates, _) {
        final disc = AnimatedContainer(
          duration: HfMotion.short,
          curve: HfMotion.curve,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: name == null ? scheme.surface : scheme.surfaceContainer,
            border: Border.all(
              color: candidates.isNotEmpty ? scheme.primary : scheme.outline,
              width: candidates.isNotEmpty ? 2.5 : 1,
            ),
          ),
          alignment: Alignment.center,
          padding: const EdgeInsets.all(3),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              name == null ? '${index + 1}' : _short(name!),
              textScaler: TextScaler.noScaling,
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: name == null
                    ? scheme.onSurfaceVariant
                    : scheme.onSurface,
              ),
            ),
          ),
        );
        return Semantics(
          label: label,
          button: true,
          onTap: onTap,
          child: ExcludeSemantics(
            child: GestureDetector(
              onTap: onTap,
              child: guestId == null
                  ? disc
                  : _GuestDraggable(
                      guestId: guestId!,
                      name: name!,
                      child: disc,
                    ),
            ),
          ),
        );
      },
    );
  }

  static String _short(String name) {
    final first = name.split(RegExp(r'\s+')).first;
    return first.length > 8 ? '${first.substring(0, 7)}…' : first;
  }
}

class _TablePainter extends CustomPainter {
  _TablePainter(
    this.shape,
    this.centres,
    this.seat,
    this.hints,
    this.fill,
    this.line,
    this.hint,
  );

  final TableShape shape;
  final List<Offset> centres;
  final double seat;
  final List<SatTogetherHint> hints;
  final Color fill, line, hint;

  @override
  void paint(Canvas canvas, Size size) {
    final fillPaint = Paint()..color = fill;
    final stroke = Paint()
      ..color = line
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    if (shape == TableShape.round) {
      final r = size.width / 2 - seat - 10;
      canvas.drawCircle(size.center(Offset.zero), r, fillPaint);
      canvas.drawCircle(size.center(Offset.zero), r, stroke);
    } else {
      final rect = Rect.fromLTRB(
        4,
        seat + 10,
        size.width - 4,
        size.height - seat - 10,
      );
      final rr = RRect.fromRectAndRadius(rect, const Radius.circular(6));
      canvas.drawRRect(rr, fillPaint);
      canvas.drawRRect(rr, stroke);
    }
    // Dotted line between neighbours who sat together last time.
    final dot = Paint()..color = hint;
    for (final h in hints) {
      final a = centres[h.seatA];
      final b = centres[h.seatB];
      final len = (b - a).distance;
      if (len == 0) continue;
      final dir = (b - a) / len;
      for (var t = seat / 2; t < len - seat / 2; t += 7) {
        canvas.drawCircle(a + dir * t, 1.8, dot);
      }
    }
  }

  @override
  bool shouldRepaint(_TablePainter old) => true;
}

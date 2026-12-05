import 'package:material_ui/material_ui.dart';

/// One exposure dial: step buttons (>= 48 dp) either side of the printed
/// mark.
/// Dragging the mark sideways also steps it.
class DialRow extends StatefulWidget {
  const DialRow({
    super.key,
    required this.id,
    required this.caption,
    required this.value,
    required this.minusTip,
    required this.plusTip,
    required this.onStep,
    required this.canMinus,
    required this.canPlus,
  });

  /// Key prefix: `<id>-minus`, `<id>-plus`, `<id>-value`.
  final String id;
  final String caption;
  final String value;
  final String minusTip;
  final String plusTip;
  final bool Function(int dir) onStep;
  final bool canMinus;
  final bool canPlus;

  @override
  State<DialRow> createState() => _DialRowState();
}

class _DialRowState extends State<DialRow> {
  static const double _dragStep = 28;
  double _drag = 0;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Row(
      children: [
        IconButton(
          key: Key('${widget.id}-minus'),
          tooltip: widget.minusTip,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 56),
          padding: EdgeInsets.zero,
          icon: const Icon(Icons.chevron_left),
          onPressed: widget.canMinus ? () => widget.onStep(-1) : null,
        ),
        Expanded(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onHorizontalDragStart: (_) => _drag = 0,
            onHorizontalDragUpdate: (d) {
              _drag += d.delta.dx;
              while (_drag >= _dragStep) {
                _drag -= _dragStep;
                widget.onStep(1);
              }
              while (_drag <= -_dragStep) {
                _drag += _dragStep;
                widget.onStep(-1);
              }
            },
            child: Semantics(
              label: '${widget.caption} ${widget.value}',
              excludeSemantics: true,
              child: Container(
                constraints: const BoxConstraints(minHeight: 48),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        widget.caption,
                        style: t.labelSmall,
                        maxLines: 1,
                      ),
                    ),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        widget.value,
                        key: Key('${widget.id}-value'),
                        style: t.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                        maxLines: 1,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        IconButton(
          key: Key('${widget.id}-plus'),
          tooltip: widget.plusTip,
          constraints: const BoxConstraints(minWidth: 48, minHeight: 56),
          padding: EdgeInsets.zero,
          icon: const Icon(Icons.chevron_right),
          onPressed: widget.canPlus ? () => widget.onStep(1) : null,
        ),
      ],
    );
  }
}

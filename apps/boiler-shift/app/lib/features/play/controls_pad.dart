import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../../game/engine/shift_sim.dart';
import '../../theme/bs_palette.dart';
import '../common/pixel_widgets.dart';

/// Touch controls for the side gutters (never over the field). Each button
/// is a hold button: pressed while a finger is on it, so several can be
/// held at once (run + jump, climb + crank).
class ControlsPad extends StatelessWidget {
  const ControlsPad.left({
    super.key,
    required this.controls,
    required this.enabled,
  }) : isLeft = true,
       onPause = null;

  const ControlsPad.right({
    super.key,
    required this.controls,
    required this.enabled,
    required this.onPause,
  }) : isLeft = false;

  /// Button size in dp (spec: >= 56 dp).
  static const double button = 64;

  final Controls controls;
  final bool enabled;
  final bool isLeft;
  final VoidCallback? onPause;

  @override
  Widget build(BuildContext context) {
    if (isLeft) {
      return Padding(
        padding: const EdgeInsets.all(8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                HoldButton(
                  key: const Key('btn-up'),
                  label: Strings.up,
                  glyph: UiGlyph.up,
                  enabled: enabled,
                  onChanged: (v) => controls.up = v,
                ),
                HoldButton(
                  key: const Key('btn-down'),
                  label: Strings.down,
                  glyph: UiGlyph.down,
                  enabled: enabled,
                  onChanged: (v) => controls.down = v,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                HoldButton(
                  key: const Key('btn-left'),
                  label: Strings.left,
                  glyph: UiGlyph.left,
                  enabled: enabled,
                  onChanged: (v) => controls.left = v,
                ),
                HoldButton(
                  key: const Key('btn-right'),
                  label: Strings.right,
                  glyph: UiGlyph.right,
                  enabled: enabled,
                  onChanged: (v) => controls.right = v,
                ),
              ],
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        children: [
          IconButton(
            key: const Key('btn-pause'),
            tooltip: Strings.pause,
            iconSize: 28,
            constraints: const BoxConstraints(minWidth: 56, minHeight: 56),
            color: BsPalette.steamWhite,
            onPressed: enabled ? onPause : null,
            icon: const Icon(Icons.pause),
          ),
          const Spacer(),
          HoldButton(
            key: const Key('btn-jump'),
            label: Strings.jump,
            glyph: UiGlyph.jump,
            enabled: enabled,
            onChanged: (v) => controls.jump = v,
          ),
          const SizedBox(height: 8),
          HoldButton(
            key: const Key('btn-crank'),
            label: Strings.crank,
            glyph: UiGlyph.crank,
            enabled: enabled,
            accent: true,
            onChanged: (v) => controls.crank = v,
          ),
        ],
      ),
    );
  }
}

class HoldButton extends StatefulWidget {
  const HoldButton({
    super.key,
    required this.label,
    required this.glyph,
    required this.onChanged,
    this.enabled = true,
    this.accent = false,
  });

  final String label;
  final UiGlyph glyph;
  final ValueChanged<bool> onChanged;
  final bool enabled;
  final bool accent;

  @override
  State<HoldButton> createState() => _HoldButtonState();
}

class _HoldButtonState extends State<HoldButton> {
  final Set<int> _pointers = {};

  void _set(bool down, int pointer) {
    if (down) {
      if (!widget.enabled) return;
      _pointers.add(pointer);
    } else {
      _pointers.remove(pointer);
    }
    final held = _pointers.isNotEmpty;
    widget.onChanged(held);
    setState(() {});
  }

  @override
  void didUpdateWidget(HoldButton old) {
    super.didUpdateWidget(old);
    if (!widget.enabled && _pointers.isNotEmpty) {
      _pointers.clear();
      widget.onChanged(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final held = _pointers.isNotEmpty;
    final base = widget.accent ? BsPalette.copperDark : BsPalette.iron;
    return Semantics(
      button: true,
      label: widget.label,
      child: Listener(
        behavior: HitTestBehavior.opaque,
        onPointerDown: (e) => _set(true, e.pointer),
        onPointerUp: (e) => _set(false, e.pointer),
        onPointerCancel: (e) => _set(false, e.pointer),
        child: Container(
          width: ControlsPad.button,
          height: ControlsPad.button,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: held ? BsPalette.copper : base,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: BsPalette.slate, width: 2),
          ),
          child: Opacity(
            opacity: widget.enabled ? 1 : 0.4,
            child: UiGlyphIcon(widget.glyph, size: 32),
          ),
        ),
      ),
    );
  }
}

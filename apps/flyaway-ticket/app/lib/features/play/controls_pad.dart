import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../../game/engine/chase_sim.dart';
import '../../theme/ft_palette.dart';
import '../common/pixel_widgets.dart';

/// Touch controls for the side gutters (never over the field). Left:
/// ▶ sprint and ◀ ease off. Right: ▲ jump / vault up, ▼ drop, Lunge.
/// Each is a hold button, so several can be held at once.
class ControlsPad extends StatelessWidget {
  const ControlsPad.left({
    super.key,
    required this.controls,
    required this.enabled,
    this.onSkip,
  }) : isLeft = true,
       onPause = null;

  const ControlsPad.right({
    super.key,
    required this.controls,
    required this.enabled,
    required this.onPause,
  }) : isLeft = false,
       onSkip = null;

  /// Button size in dp (spec: >= 56 dp).
  static const double button = 64;

  /// Gutter width.
  static const double gutter = button + 12 * 2;

  final Controls controls;
  final bool enabled;
  final bool isLeft;
  final VoidCallback? onPause;

  /// Shown during the opening flip.
  final VoidCallback? onSkip;

  @override
  Widget build(BuildContext context) {
    final skip = onSkip;
    if (isLeft) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          children: [
            if (skip != null)
              TextButton(
                key: const Key('btn-skip'),
                style: TextButton.styleFrom(
                  minimumSize: const Size(56, 56),
                  foregroundColor: FtPalette.lampCream,
                ),
                onPressed: skip,
                child: const Text(Strings.skip),
              ),
            const Spacer(),
            HoldButton(
              key: const Key('btn-sprint'),
              label: Strings.sprint,
              frame: 'btn_right',
              enabled: enabled,
              onChanged: (v) => controls.right = v,
            ),
            const SizedBox(height: 8),
            HoldButton(
              key: const Key('btn-ease'),
              label: Strings.easeOff,
              frame: 'btn_left',
              enabled: enabled,
              onChanged: (v) => controls.left = v,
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
            color: FtPalette.lampCream,
            onPressed: enabled ? onPause : null,
            icon: const Icon(Icons.pause),
          ),
          const Spacer(),
          HoldButton(
            key: const Key('btn-up'),
            label: Strings.up,
            frame: 'btn_up',
            enabled: enabled,
            onChanged: (v) => controls.up = v,
          ),
          const SizedBox(height: 8),
          HoldButton(
            key: const Key('btn-down'),
            label: Strings.down,
            frame: 'btn_down',
            enabled: enabled,
            onChanged: (v) => controls.down = v,
          ),
          const SizedBox(height: 8),
          HoldButton(
            key: const Key('btn-lunge'),
            label: Strings.lunge,
            frame: 'btn_lunge',
            enabled: enabled,
            accent: true,
            onChanged: (v) => controls.lunge = v,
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
    required this.frame,
    required this.onChanged,
    this.enabled = true,
    this.accent = false,
  });

  final String label;

  /// Glyph frame in ui.png.
  final String frame;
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
    widget.onChanged(_pointers.isNotEmpty);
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
    final base = widget.accent ? FtPalette.pinkDark : FtPalette.violetMid;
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
            color: held ? FtPalette.ticketPink : base,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: FtPalette.plum, width: 2),
          ),
          child: Opacity(
            opacity: widget.enabled ? 1 : 0.4,
            child: AtlasSprite(
              'ui',
              widget.frame,
              scale: 2,
              fallback: Text(
                widget.label.substring(0, 1),
                style: const TextStyle(color: FtPalette.lampCream),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

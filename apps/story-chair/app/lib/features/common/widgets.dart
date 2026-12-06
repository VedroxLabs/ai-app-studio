import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../theme/bv_palette.dart';

/// The eight senior glyphs from asset-art. Always paired with a text label.
enum Glyph { speak, stop, play, send, listen, another, saved, shelf }

class GlyphIcon extends StatelessWidget {
  const GlyphIcon(this.glyph, {super.key, this.color, this.size = 32});

  final Glyph glyph;
  final Color? color;
  final double size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/glyphs/${glyph.name}.png',
    width: size,
    height: size,
    color: color ?? IconTheme.of(context).color ?? BvPalette.deepMaroon,
    excludeFromSemantics: true,
  );
}

/// Full-width button with a text label (and optional glyph), at least 64 dp.
class BigButton extends StatelessWidget {
  const BigButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.glyph,
    this.primary = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final Glyph? glyph;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final fg = primary ? BvPalette.onMaroon : BvPalette.deepMaroon;
    final child = Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (glyph != null) ...[
          GlyphIcon(glyph!, color: fg, size: 30),
          const SizedBox(width: 12),
        ],
        Flexible(child: Text(label, textAlign: TextAlign.center)),
      ],
    );
    return SizedBox(
      width: double.infinity,
      child: primary
          ? FilledButton(onPressed: onPressed, child: child)
          : OutlinedButton(onPressed: onPressed, child: child),
    );
  }
}

/// Giant round marigold "Speak" / "Stop" button, at least 160 dp, with a
/// maroon label >= 24 sp bold (5.65:1, AAA for large text; see ASSETS.md).
class RoundActionButton extends StatelessWidget {
  const RoundActionButton({
    super.key,
    required this.label,
    required this.glyph,
    required this.onPressed,
  });

  final String label;
  final Glyph glyph;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: BvPalette.marigold,
        shape: const CircleBorder(
          side: BorderSide(color: BvPalette.deepMaroon, width: 3),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppTheme.recordButtonSize,
              minHeight: AppTheme.recordButtonSize,
            ),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GlyphIcon(glyph, color: BvPalette.deepMaroon, size: 48),
                  const SizedBox(height: 6),
                  Text(
                    label,
                    textAlign: TextAlign.center,
                    style: AppTheme.text(AppTheme.recordLabelSize, bold: true),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Scrolling page body, so 200% system font never clips.
class PageBody extends StatelessWidget {
  const PageBody({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      ),
    );
  }
}

const Widget gap16 = SizedBox(height: 16);
const Widget gap24 = SizedBox(height: 24);

/// A confirm dialog with big, labelled buttons. Returns true on confirm.
Future<bool> confirm(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  required String cancelLabel,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: SingleChildScrollView(child: Text(body)),
      actionsOverflowDirection: VerticalDirection.up,
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancelLabel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// A message that stays until the user closes it (no auto-dismiss).
void showNotice(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(message), showCloseIcon: true, persist: true),
    );
}

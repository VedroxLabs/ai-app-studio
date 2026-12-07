import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../../theme/hf_palette.dart';
import '../cards/card_ops.dart';
import '../cards/card_painter.dart';

/// A tinted glyph from assets/glyphs.
class Glyph extends StatelessWidget {
  const Glyph(this.name, {super.key, this.size = 24, this.color});

  final String name;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) => ImageIcon(
    AssetImage('assets/glyphs/$name.png'),
    size: size,
    color: color ?? IconTheme.of(context).color,
  );
}

/// The host's monogram in the theme's ink.
class MonogramView extends StatelessWidget {
  const MonogramView({
    super.key,
    required this.initials,
    required this.crest,
    this.size = 120,
  });

  final String initials;
  final String crest;
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: size,
    height: size,
    child: CardFaceView(
      face: monogramFace(
        initials,
        crest,
        ink: Theme.of(context).colorScheme.onSurface,
      ),
      paper: false,
    ),
  );
}

/// Crest style picker: a row of small monograms.
class CrestPicker extends StatelessWidget {
  const CrestPicker({
    super.key,
    required this.initials,
    required this.selected,
    required this.onSelected,
  });

  final String initials;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Wrap(
      spacing: HfSpace.s,
      runSpacing: HfSpace.s,
      children: [
        for (final style in Crests.styles)
          Semantics(
            button: true,
            selected: style == selected,
            label: '${Strings.crestStyleLabel}: $style',
            child: InkWell(
              borderRadius: BorderRadius.circular(HfSpace.radius),
              onTap: () {
                HapticFeedback.selectionClick();
                onSelected(style);
              },
              child: AnimatedContainer(
                duration: HfMotion.short,
                curve: HfMotion.curve,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(HfSpace.radius),
                  border: Border.all(
                    color: style == selected
                        ? scheme.primary
                        : scheme.outlineVariant,
                    width: style == selected ? 2 : 0.6,
                  ),
                ),
                child: ExcludeSemantics(
                  child: MonogramView(
                    initials: initials.isEmpty ? 'H' : initials,
                    crest: style,
                    size: 52,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// A section heading in tracked small caps.
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: HfSpace.l, bottom: HfSpace.s),
    child: Semantics(
      header: true,
      child: Text(
        text.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
          letterSpacing: 1.6,
          fontWeight: FontWeight.w600,
          color: Theme.of(context).colorScheme.onSurfaceVariant,
        ),
      ),
    ),
  );
}

/// Purposeful empty state.
class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.glyph, required this.text});

  final String glyph;
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(HfSpace.xl),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Glyph(glyph, size: 48, color: Theme.of(context).colorScheme.outline),
        const SizedBox(height: HfSpace.m),
        Text(
          text,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge
              ?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
        ),
      ],
    ),
  );
}

Future<bool> confirm(
  BuildContext context, {
  required String message,
  required String action,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text(Strings.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(context, true),
          child: Text(action),
        ),
      ],
    ),
  );
  if (ok == true) HapticFeedback.lightImpact();
  return ok ?? false;
}

void showMessage(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// A blocking progress dialog with a message (no silent spinners).
Future<T> withProgress<T>(
  BuildContext context,
  String message,
  Future<T> Function(ValueNotifier<double?> progress) job,
) async {
  final progress = ValueNotifier<double?>(null);
  showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (context) => PopScope(
      canPop: false,
      child: AlertDialog(
        content: ValueListenableBuilder<double?>(
          valueListenable: progress,
          builder: (context, value, _) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(message),
              const SizedBox(height: HfSpace.m),
              LinearProgressIndicator(value: value),
            ],
          ),
        ),
      ),
    ),
  );
  try {
    return await job(progress);
  } finally {
    if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
    progress.dispose();
  }
}

import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../runway/runway.dart';

String verdictWord(Verdict v) => switch (v) {
  Verdict.makesIt => Strings.makesIt,
  Verdict.tight => Strings.tight,
  Verdict.short => Strings.short,
};

IconData verdictIcon(Verdict v) => switch (v) {
  Verdict.makesIt => Icons.flag,
  Verdict.tight => Icons.outlined_flag,
  Verdict.short => Icons.report_outlined,
};

/// Small pill with the verdict word, used on project cards.
class VerdictChip extends StatelessWidget {
  const VerdictChip({super.key, required this.verdict});

  final Verdict verdict;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = AppTheme.verdictColors(
      verdict,
      Theme.of(context).brightness,
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(verdictIcon(verdict), size: 16, color: fg),
          const SizedBox(width: 4),
          Text(
            verdictWord(verdict),
            style: TextStyle(color: fg, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// A runway strip: the yarn's reach against the finish line.
///
/// The filled part is the rows of yarn left; the flag marks the rows to go.
class RunwayBar extends StatelessWidget {
  const RunwayBar({
    super.key,
    required this.rowsLeft,
    required this.rowsNeeded,
    required this.verdict,
  });

  final int rowsLeft;
  final int rowsNeeded;
  final Verdict verdict;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final left = rowsLeft < 0 ? 0 : rowsLeft;
    final span = (left > rowsNeeded ? left : rowsNeeded).clamp(1, 1 << 30);
    final fill = verdict == Verdict.short
        ? AppTheme.shortRed
        : AppTheme.sunflower;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final flagX = w * rowsNeeded / span;
        return SizedBox(
          height: 44,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 18,
                height: 14,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppTheme.sky.withValues(alpha: 0.45),
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
              ),
              Positioned(
                left: 0,
                top: 18,
                height: 14,
                width: w * left / span,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: fill,
                    borderRadius: BorderRadius.circular(7),
                  ),
                ),
              ),
              // Dashed centre line: the runway markings.
              Positioned(
                left: 6,
                right: 6,
                top: 24,
                height: 2,
                child: Row(
                  children: List.generate(
                    12,
                    (_) => Expanded(
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        color: scheme.onSurface.withValues(alpha: 0.35),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: (flagX - 10).clamp(0, w - 20),
                top: 0,
                child: Icon(Icons.flag, size: 20, color: scheme.onSurface),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// A numeric text field with the unit as suffix.
class NumberField extends StatelessWidget {
  const NumberField({
    super.key,
    required this.controller,
    required this.label,
    this.suffix,
    this.error,
    this.helper,
    this.signed = false,
    this.decimal = true,
    this.onChanged,
  });

  final TextEditingController controller;
  final String label;
  final String? suffix;
  final String? error;
  final String? helper;
  final bool signed;
  final bool decimal;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      onChanged: onChanged,
      keyboardType: TextInputType.numberWithOptions(
        decimal: decimal,
        signed: signed,
      ),
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        errorText: error,
        errorMaxLines: 3,
        helperText: helper,
        helperMaxLines: 2,
      ),
    );
  }
}

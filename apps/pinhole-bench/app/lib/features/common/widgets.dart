import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

/// Bottom action bar, pinned (never floating), with a divider and
/// [ContentBanner.actionBarTopPadding] above its button, so a banner that
/// scrolls under its edge still keeps 32 dp from the button.
class PinnedBar extends StatelessWidget {
  const PinnedBar({super.key, required this.child, this.message});

  final Widget child;

  /// Inline note above the button (e.g. a full list).
  final String? message;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Divider(height: 1),
          if (message != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Text(
                message!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(
              16,
              ContentBanner.actionBarTopPadding,
              16,
              8,
            ),
            child: SizedBox(width: double.infinity, child: child),
          ),
        ],
      ),
    );
  }
}

/// A typed decimal field with an inline error.
class NumberField extends StatelessWidget {
  const NumberField({
    super.key,
    required this.controller,
    required this.label,
    this.suffix,
    this.error,
    this.onChanged,
    this.hint,
  });

  final TextEditingController controller;
  final String label;
  final String? suffix;
  final String? error;
  final String? hint;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      onChanged: onChanged,
      decoration: InputDecoration(
        labelText: label,
        suffixText: suffix,
        errorText: error,
        errorMaxLines: 2,
        hintText: hint,
      ),
    );
  }
}

/// Label/value row in a result card.
class ValueRow extends StatelessWidget {
  const ValueRow({
    super.key,
    required this.label,
    required this.value,
    this.valueKey,
    this.emphasis = false,
  });

  final String label;
  final String value;
  final Key? valueKey;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: Text(label, style: t.bodyMedium)),
          const SizedBox(width: 12),
          Flexible(
            child: Text(
              value,
              key: valueKey,
              textAlign: TextAlign.end,
              style: emphasis
                  ? t.titleLarge?.copyWith(fontWeight: FontWeight.w600)
                  : t.titleSmall,
            ),
          ),
        ],
      ),
    );
  }
}

/// A small pill (badge) for coverage and "extrapolated".
class Pill extends StatelessWidget {
  const Pill({super.key, required this.text, this.warn = false});

  final String text;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: warn ? s.secondary : s.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: warn ? s.onSecondary : s.onSurface),
      ),
    );
  }
}

Future<bool> confirmDelete(
  BuildContext context, {
  required String title,
  required String body,
  required String cancel,
  required String delete,
}) async {
  final ok = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(cancel),
        ),
        TextButton(
          key: const Key('confirm-delete'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(delete),
        ),
      ],
    ),
  );
  return ok ?? false;
}

/// A one-field dialog that owns its controller (disposed with the dialog,
/// after its exit animation). Returns the trimmed text, or null on cancel.
class TextPromptDialog extends StatefulWidget {
  const TextPromptDialog({
    super.key,
    required this.title,
    required this.initial,
    required this.maxLength,
    required this.cancel,
    required this.save,
    this.label,
    this.hint,
    this.allowEmpty = false,
    this.fieldKey,
    this.saveKey,
  });

  final String title;
  final String initial;
  final int maxLength;
  final String cancel;
  final String save;
  final String? label;
  final String? hint;
  final bool allowEmpty;
  final Key? fieldKey;
  final Key? saveKey;

  @override
  State<TextPromptDialog> createState() => _TextPromptDialogState();
}

class _TextPromptDialogState extends State<TextPromptDialog> {
  late final TextEditingController _c = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = _c.text.trim();
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: widget.fieldKey,
        controller: _c,
        autofocus: true,
        maxLength: widget.maxLength,
        decoration: InputDecoration(
          labelText: widget.label,
          hintText: widget.hint,
        ),
        onChanged: (_) => setState(() {}),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(widget.cancel),
        ),
        TextButton(
          key: widget.saveKey,
          onPressed: text.isEmpty && !widget.allowEmpty
              ? null
              : () => Navigator.of(context).pop(text),
          child: Text(widget.save),
        ),
      ],
    );
  }
}

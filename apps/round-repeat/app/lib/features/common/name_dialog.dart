import 'package:material_ui/material_ui.dart';

import '../../engine/limits.dart';
import '../../strings.dart';

/// Asks for a name (1–40 characters). Returns null on cancel.
Future<String?> askName(
  BuildContext context, {
  required String title,
  required String initial,
}) => showDialog<String>(
  context: context,
  builder: (context) => _NameDialog(title: title, initial: initial),
);

class _NameDialog extends StatefulWidget {
  const _NameDialog({required this.title, required this.initial});

  final String title;
  final String initial;

  @override
  State<_NameDialog> createState() => _NameDialogState();
}

class _NameDialogState extends State<_NameDialog> {
  late final _controller = TextEditingController(text: widget.initial);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final name = _controller.text.trim();
    final ok = name.isNotEmpty;
    return AlertDialog(
      title: Text(widget.title),
      content: TextField(
        key: const Key('field-name'),
        controller: _controller,
        autofocus: true,
        maxLength: maxNameLength,
        decoration: InputDecoration(
          labelText: Strings.nameLabel,
          errorText: ok ? null : Strings.nameEmpty,
        ),
        onChanged: (_) => setState(() {}),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(Strings.cancel),
        ),
        TextButton(
          key: const Key('name-ok'),
          onPressed: ok ? () => Navigator.of(context).pop(name) : null,
          child: const Text(Strings.save),
        ),
      ],
    );
  }
}

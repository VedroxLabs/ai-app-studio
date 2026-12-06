import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../common/widgets.dart';
import '../core/app_scope.dart';

/// Family-typed questions: add, edit, delete. They come first in the queue.
class OwnQuestionsScreen extends StatelessWidget {
  const OwnQuestionsScreen({super.key});

  Future<String?> _ask(BuildContext context, {String initial = ''}) =>
      showDialog<String>(
        context: context,
        builder: (_) => _QuestionDialog(initial: initial),
      );

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final ctrl = AppScope.of(context);
    final deps = AppScope.depsOf(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.ownQuestionsTitle)),
      body: PageBody(
        children: [
          Text(s.ownQuestionsIntro),
          gap16,
          BigButton(
            label: s.addQuestion,
            primary: true,
            onPressed: () async {
              final t = await _ask(context);
              if (t != null) await ctrl.addCustom(t, deps.clock());
            },
          ),
          gap24,
          if (ctrl.custom.isEmpty) Text(s.noOwnQuestions),
          for (final q in ctrl.custom)
            Card(
              color: Theme.of(context).colorScheme.surface,
              shape: RoundedRectangleBorder(
                side: const BorderSide(width: 1.5),
                borderRadius: BorderRadius.circular(16),
              ),
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      q.text,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    gap16,
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        OutlinedButton(
                          onPressed: () async {
                            final t = await _ask(context, initial: q.text);
                            if (t != null) await ctrl.editCustom(q.id, t);
                          },
                          child: Text(s.edit),
                        ),
                        OutlinedButton(
                          onPressed: () async {
                            final ok = await confirm(
                              context,
                              title: s.delete,
                              body: q.text,
                              confirmLabel: s.delete,
                              cancelLabel: s.cancel,
                            );
                            if (ok) await ctrl.deleteCustom(q.id);
                          },
                          child: Text(s.delete),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _QuestionDialog extends StatefulWidget {
  const _QuestionDialog({required this.initial});

  final String initial;

  @override
  State<_QuestionDialog> createState() => _QuestionDialogState();
}

class _QuestionDialogState extends State<_QuestionDialog> {
  late final TextEditingController _field = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return AlertDialog(
      title: Text(s.questionLabel),
      content: SingleChildScrollView(
        child: TextField(
          controller: _field,
          autofocus: true,
          minLines: 2,
          maxLines: 5,
          maxLength: 200,
          style: Theme.of(context).textTheme.bodyLarge,
          decoration: InputDecoration(labelText: s.questionLabel),
        ),
      ),
      actionsOverflowDirection: VerticalDirection.up,
      actions: [
        OutlinedButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(s.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_field.text),
          child: Text(s.save),
        ),
      ],
    );
  }
}

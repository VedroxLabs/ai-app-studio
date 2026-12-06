import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../common/widgets.dart';
import '../core/app_scope.dart';
import '../questions/own_questions_screen.dart';
import '../reminder/reminder_flow.dart';
import '../settings/deck_choices.dart';

/// Screen 2: optional set-up for the family helper. Everything skippable;
/// the reminder stays off unless someone sets a time [SC-9]. No ads.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  late final TextEditingController _name = TextEditingController(
    text: AppScope.read(context).name,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final ctrl = AppScope.read(context);
    await ctrl.setName(_name.text);
    await ctrl.finishSetup();
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final ctrl = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(s.setupTitle)),
      body: PageBody(
        children: [
          Text(s.setupIntro, style: text.bodyLarge),
          gap24,
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            style: text.bodyLarge,
            decoration: InputDecoration(
              labelText: s.nameLabel,
              helperText: s.nameHint,
              helperMaxLines: 3,
            ),
          ),
          gap24,
          Text(s.decksTitle, style: text.titleLarge),
          const DeckChoices(),
          gap16,
          BigButton(
            label: s.ownQuestionsButton,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const OwnQuestionsScreen(),
              ),
            ),
          ),
          gap24,
          Text(s.reminderTitle, style: text.titleLarge),
          const SizedBox(height: 8),
          ReminderControls(controller: ctrl),
          gap24,
          BigButton(label: s.start, primary: true, onPressed: _start),
        ],
      ),
    );
  }
}

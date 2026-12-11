import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/strings.dart';
import '../common/widgets.dart';
import '../core/app_scope.dart';
import '../questions/own_questions_screen.dart';
import '../reminder/reminder_flow.dart';
import 'deck_choices.dart';

/// Screen 9. App settings above the studio compliance tiles (privacy policy,
/// privacy options, licences). No ads.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final TextEditingController _name = TextEditingController(
    text: AppScope.read(context).name,
  );

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _setLang(AppLang lang) async {
    await AppScope.read(context).setLang(lang);
    if (mounted) await refreshReminderText(context);
  }

  Future<void> _deleteAll() async {
    final s = Strings.of(context);
    final ok = await confirm(
      context,
      title: s.deleteAllTitle,
      body: s.deleteAllBody,
      confirmLabel: s.delete,
      cancelLabel: s.cancel,
    );
    if (!ok || !mounted) return;
    final deps = AppScope.depsOf(context);
    await deps.player.stop();
    deps.stories.deleteAll();
    if (mounted) showNotice(context, s.allDeleted);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final ctrl = AppScope.of(context);
    final text = Theme.of(context).textTheme;
    final services = AppScope.servicesOf(context);
    Widget heading(String t) => Padding(
      padding: const EdgeInsets.only(top: 28, bottom: 8),
      child: Text(t, style: text.titleLarge),
    );
    return Scaffold(
      appBar: AppBar(title: Text(s.settings)),
      body: PageBody(
        children: [
          heading(s.languageSetting),
          Row(
            children: [
              for (final lang in AppLang.values) ...[
                Expanded(
                  child: lang == ctrl.lang
                      ? FilledButton(
                          onPressed: () => _setLang(lang),
                          child: Text(
                            lang == AppLang.hi
                                ? s.hindiButton
                                : s.englishButton,
                          ),
                        )
                      : OutlinedButton(
                          onPressed: () => _setLang(lang),
                          child: Text(
                            lang == AppLang.hi
                                ? s.hindiButton
                                : s.englishButton,
                          ),
                        ),
                ),
                if (lang == AppLang.en) const SizedBox(width: 12),
              ],
            ],
          ),
          gap16,
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: ctrl.autoRead,
            title: Text(s.autoRead),
            onChanged: ctrl.setAutoRead,
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            value: ctrl.includeCard,
            title: Text(s.includeCard),
            onChanged: ctrl.setIncludeCard,
          ),
          heading(s.nameLabel),
          TextField(
            controller: _name,
            textCapitalization: TextCapitalization.words,
            style: text.bodyLarge,
            decoration: InputDecoration(
              helperText: s.nameHint,
              helperMaxLines: 3,
            ),
            onSubmitted: ctrl.setName,
          ),
          const SizedBox(height: 12),
          BigButton(label: s.save, onPressed: () => ctrl.setName(_name.text)),
          heading(s.decksTitle),
          const DeckChoices(),
          heading(s.ownQuestionsTitle),
          BigButton(
            label: s.ownQuestionsButton,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const OwnQuestionsScreen(),
              ),
            ),
          ),
          heading(s.reminderTitle),
          ReminderControls(controller: ctrl),
          heading(s.myStories),
          Text(s.backupNote, key: const Key('settings-backup-note')),
          gap16,
          Text(s.privacyLine),
          gap16,
          BigButton(label: s.deleteAll, onPressed: _deleteAll),
          heading(s.aboutTitle),
          StudioSettingsTiles(
            services: services,
            appName: Strings.appName,
            labels: StudioSettingsLabels.forLanguageCode(ctrl.lang.code),
          ),
          gap16,
          Text(s.credits, style: text.bodySmall),
        ],
      ),
    );
  }
}

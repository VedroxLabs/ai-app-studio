import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/strings.dart';

/// Screen 1: first-run language choice. Shown only when the device is not
/// set to Hindi. Both labels are written in their own language.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final reg = AppScope.of(context).register;
    Future<void> pick(String lang) =>
        reg.updateSettings(reg.settings.copyWith(language: lang));
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  '${FixedText.appNameHi}\n${FixedText.appName}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const SizedBox(height: 12),
                const Text(
                  'भाषा चुनें · Choose language',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                FilledButton(
                  key: const Key('lang-hi'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(72),
                  ),
                  onPressed: () => pick('hi'),
                  child: const Text(
                    FixedText.hindi,
                    style: TextStyle(fontSize: 24),
                  ),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  key: const Key('lang-en'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(72),
                  ),
                  onPressed: () => pick('en'),
                  child: const Text(
                    FixedText.english,
                    style: TextStyle(fontSize: 24),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

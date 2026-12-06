import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../common/widgets.dart';
import '../core/app_scope.dart';

/// Screen 1: first-run language choice. No ads.
class LanguageScreen extends StatelessWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final ctrl = AppScope.read(context);
    return Scaffold(
      body: PageBody(
        children: [
          gap24,
          Text(
            Strings.appName,
            textAlign: TextAlign.center,
            style: AppTheme.text(AppTheme.questionSize, bold: true),
          ),
          Text(
            'रोज़ एक सवाल',
            textAlign: TextAlign.center,
            style: AppTheme.text(28, bold: true),
          ),
          gap24,
          Text(
            s.languageTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodyLarge,
          ),
          gap24,
          BigButton(
            label: s.hindiButton,
            primary: true,
            onPressed: () => ctrl.setLang(AppLang.hi),
          ),
          gap16,
          BigButton(
            label: s.englishButton,
            primary: true,
            onPressed: () => ctrl.setLang(AppLang.en),
          ),
        ],
      ),
    );
  }
}

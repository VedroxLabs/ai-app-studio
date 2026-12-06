import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../features/core/app_controller.dart';
import '../features/core/app_scope.dart';
import '../features/core/services.dart';
import '../features/onboarding/language_screen.dart';
import '../features/onboarding/setup_screen.dart';
import '../features/today/today_screen.dart';
import 'strings.dart';
import 'theme.dart';

class StudioApp extends StatelessWidget {
  const StudioApp({
    super.key,
    required this.services,
    required this.controller,
    required this.deps,
  });

  final StudioServices services;
  final AppController controller;
  final AppDeps deps;

  @override
  Widget build(BuildContext context) {
    return AppScope(
      controller: controller,
      deps: deps,
      services: services,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => MaterialApp(
          title: Strings.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          themeMode: ThemeMode.light,
          locale: controller.lang.locale,
          supportedLocales: [for (final l in AppLang.values) l.locale],
          localizationsDelegates: GlobalMaterialLocalizations.delegates,
          home: const HomeGate(),
        ),
      ),
    );
  }
}

/// First run: Language → Setup → Today. Afterwards the app opens on Today
/// [U6].
class HomeGate extends StatelessWidget {
  const HomeGate({super.key});

  @override
  Widget build(BuildContext context) {
    final ctrl = AppScope.of(context);
    if (!ctrl.languageChosen) return const LanguageScreen();
    if (!ctrl.setupDone) return const SetupScreen();
    return const TodayScreen();
  }
}

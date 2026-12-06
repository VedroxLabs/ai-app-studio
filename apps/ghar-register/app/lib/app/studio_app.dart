import 'dart:io';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../features/export/year_pdf.dart';
import '../features/home/home_shell.dart';
import '../features/onboarding/add_vendors_screen.dart';
import '../features/onboarding/language_screen.dart';
import '../features/platform/file_share.dart';
import '../features/platform/reminders.dart';
import '../features/register/presets.dart';
import '../features/register/register_controller.dart';
import '../features/register/sqlite_store.dart';
import '../features/register/store.dart';
import 'app_config.dart';
import 'app_scope.dart';
import 'strings.dart';
import 'theme.dart';

class StudioApp extends StatefulWidget {
  const StudioApp({
    super.key,
    required this.services,
    this.store,
    this.clock = DateTime.now,
    this.reminders,
    this.sharer,
    this.cacheDir,
    this.yearPdf,
    this.deviceLanguage,
  });

  final StudioServices services;

  /// Defaults to SQLite on the device.
  final RegisterStore? store;
  final DateTime Function() clock;
  final ReminderScheduler? reminders;
  final FileSharer? sharer;
  final Future<Directory> Function()? cacheDir;
  final YearPdfMaker? yearPdf;

  /// Device language code; defaults to the platform locale.
  final String? deviceLanguage;

  @override
  State<StudioApp> createState() => _StudioAppState();
}

class _StudioAppState extends State<StudioApp> {
  AppDeps? _deps;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final presets = await ServicePreset.load(rootBundle);
      final register = RegisterController(
        store: widget.store ?? SqliteRegisterStore(),
        clock: widget.clock,
        presets: presets,
      );
      await register.load();
      final deps = AppDeps(
        services: widget.services,
        register: register,
        reminders: widget.reminders ?? LocalReminderScheduler(),
        sharer: widget.sharer ?? SystemFileSharer(),
        cacheDir: widget.cacheDir ?? appCacheDir,
        yearPdf: widget.yearPdf ?? RasterYearPdfMaker(),
      );
      // Language follows the device: Hindi devices skip the picker.
      final device =
          widget.deviceLanguage ??
          WidgetsBinding.instance.platformDispatcher.locale.languageCode;
      if (register.settings.language == null && device == 'hi') {
        await register.updateSettings(
          register.settings.copyWith(language: 'hi'),
        );
      }
      // Keep the reminder in step with the setting (the plugin also restores
      // it after a reboot).
      final s = register.settings;
      if (s.reminderOn) {
        await deps.reminders.scheduleDaily(
          hour: s.reminderMinutes ~/ 60,
          minute: s.reminderMinutes % 60,
        );
      }
      if (mounted) setState(() => _deps = deps);
    } catch (e) {
      debugPrint('Register failed to load: $e');
      if (mounted) setState(() => _error = e);
    }
  }

  @override
  Widget build(BuildContext context) {
    final deps = _deps;
    if (deps == null) {
      return MaterialApp(
        title: AppConfig.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: Scaffold(
          body: Center(
            child: _error == null
                ? const CircularProgressIndicator()
                : const Padding(
                    padding: EdgeInsets.all(24),
                    child: Text(
                      'रजिस्टर नहीं खुला। ऐप फिर से खोलें।\n'
                      'Could not open the register. Please reopen the app.',
                      textAlign: TextAlign.center,
                    ),
                  ),
          ),
        ),
      );
    }
    return AppScope(
      deps: deps,
      child: ListenableBuilder(
        listenable: deps.register,
        builder: (context, _) {
          final lang = deps.register.settings.language;
          return MaterialApp(
            title: AppConfig.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            locale: Locale(lang ?? 'hi'),
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            home: const RootGate(),
          );
        },
      ),
    );
  }
}

/// First run: language (if the device is not Hindi), then vendors, then Aaj.
/// Aaj is home from then on.
class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final settings = AppScope.of(context).register.settings;
    if (settings.language == null) return const LanguageScreen();
    if (!settings.setupDone) {
      return const AddVendorsScreen(firstRun: true);
    }
    return const HomeShell();
  }
}

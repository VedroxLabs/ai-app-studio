import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../features/export/year_pdf.dart';
import '../features/platform/file_share.dart';
import '../features/platform/reminders.dart';
import '../features/register/register_controller.dart';
import 'strings.dart';

/// Everything screens need, made once in [StudioApp]. Tests swap the
/// platform pieces for fakes.
class AppDeps {
  AppDeps({
    required this.services,
    required this.register,
    required this.reminders,
    required this.sharer,
    required this.cacheDir,
    required this.yearPdf,
  });

  final StudioServices services;
  final RegisterController register;
  final ReminderScheduler reminders;
  final FileSharer sharer;
  final Future<Directory> Function() cacheDir;
  final YearPdfMaker yearPdf;
}

/// Gives widgets the [AppDeps] and rebuilds them when the register changes.
class AppScope extends InheritedNotifier<RegisterController> {
  AppScope({super.key, required this.deps, required super.child})
    : super(notifier: deps.register);

  final AppDeps deps;

  static AppDeps of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppScope>()!.deps;

  /// Without subscribing to changes (for callbacks).
  static AppDeps read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<AppScope>()!.deps;
}

extension AppContext on BuildContext {
  AppLocalizations get s => AppLocalizations.of(this);

  bool get isHindi => Localizations.localeOf(this).languageCode == 'hi';

  /// Number/date formatter for the current language and numeral setting.
  Fmt get fmt => Fmt(
    hindi: isHindi,
    hindiDigits: AppScope.of(this).register.settings.hindiNumerals,
  );
}

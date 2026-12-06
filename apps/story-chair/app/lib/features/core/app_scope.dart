import 'package:flutter/widgets.dart';
import 'package:studio_core/studio_core.dart';

import 'app_controller.dart';
import 'services.dart';

/// Hands the controller, platform services and studio services to screens.
class AppScope extends InheritedNotifier<AppController> {
  const AppScope({
    super.key,
    required AppController controller,
    required this.deps,
    required this.services,
    required super.child,
  }) : super(notifier: controller);

  final AppDeps deps;
  final StudioServices services;

  static AppScope _scope(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope above this widget');
    return scope!;
  }

  static AppScope _peek(BuildContext context) {
    final scope = context.getInheritedWidgetOfExactType<AppScope>();
    assert(scope != null, 'No AppScope above this widget');
    return scope!;
  }

  /// The controller. Rebuilds the caller when settings change.
  static AppController of(BuildContext context) => _scope(context).notifier!;

  /// The controller without a rebuild dependency (for event handlers).
  static AppController read(BuildContext context) => _peek(context).notifier!;

  static AppDeps depsOf(BuildContext context) => _peek(context).deps;

  static StudioServices servicesOf(BuildContext context) =>
      _peek(context).services;
}

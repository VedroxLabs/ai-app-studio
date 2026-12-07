import 'package:material_ui/material_ui.dart';

import '../features/data/folio_controller.dart';
import '../features/platform/file_export.dart';

/// Gives every screen the controller and the file exporter.
class FolioScope extends InheritedNotifier<FolioController> {
  const FolioScope({
    super.key,
    required FolioController controller,
    required this.files,
    required super.child,
  }) : super(notifier: controller);

  final FileExport files;

  static FolioController of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FolioScope>()!.notifier!;

  /// Without listening (for callbacks).
  static FolioController read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FolioScope>()!.notifier!;

  static FileExport filesOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<FolioScope>()!.files;
}

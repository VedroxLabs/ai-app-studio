import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_config.dart';
import '../../app/app_scope.dart';
import '../../app/strings.dart';
import '../common/widgets.dart';
import '../designer/designer_screen.dart';
import '../engine/optics.dart';
import '../exposure/exposure_screen.dart';
import '../films/films_screen.dart';
import '../settings/settings_screen.dart';
import '../solargraphy/solargraphy_screen.dart';
import '../storage/models.dart';

/// Home: saved cameras. With [openDesigner] (no camera yet) the Designer is
/// opened on top at once [B2]. Exposure is reachable only from a card here.
class CamerasScreen extends StatefulWidget {
  const CamerasScreen({
    super.key,
    required this.scope,
    this.openDesigner = false,
  });

  final AppScope scope;
  final bool openDesigner;

  @override
  State<CamerasScreen> createState() => _CamerasScreenState();
}

class _CamerasScreenState extends State<CamerasScreen> {
  final _bannerKey = GlobalKey();
  late bool _openingDesigner = widget.openDesigner;

  AppScope get scope => widget.scope;

  @override
  void initState() {
    super.initState();
    if (_openingDesigner) {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        if (!mounted) return;
        final nav = Navigator.of(context);
        final route = PageRouteBuilder<void>(
          transitionDuration: Duration.zero,
          reverseTransitionDuration: const Duration(milliseconds: 200),
          pageBuilder: (_, _, _) => DesignerScreen(scope: scope),
          transitionsBuilder: (_, a, _, child) =>
              FadeTransition(opacity: a, child: child),
        );
        setState(() => _openingDesigner = false);
        await nav.push(route);
      });
    }
  }

  Future<void> _push(Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  bool get _full => scope.store.cameras.length >= maxCameras;

  Future<void> _delete(Camera c) async {
    final ok = await confirmDelete(
      context,
      title: Strings.deleteCameraTitle,
      body: Strings.deleteCameraBody,
      cancel: Strings.cancel,
      delete: Strings.delete,
    );
    if (ok) await scope.store.deleteCamera(c.id);
  }

  @override
  Widget build(BuildContext context) {
    final services = scope.services;
    // No ads in the first session; the slot waits for consent-gated
    // readiness. It sits at the end of the content, never under the bar.
    final banner = ContentBanner(
      key: _bannerKey,
      ads: services.ads,
      session: services.session,
      hideInFirstSession: true,
    );
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConfig.appName),
        actions: [
          IconButton(
            tooltip: Strings.filmsTitle,
            icon: const Icon(Icons.local_movies_outlined),
            onPressed: () => _push(FilmsScreen(scope: scope)),
          ),
          IconButton(
            tooltip: Strings.solarTitle,
            icon: const Icon(Icons.wb_sunny_outlined),
            onPressed: () => _push(SolargraphyScreen(scope: scope)),
          ),
          IconButton(
            tooltip: Strings.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _push(SettingsScreen(services: services)),
          ),
        ],
      ),
      body: _openingDesigner
          ? const SizedBox.shrink()
          : ListenableBuilder(
              listenable: scope.store,
              builder: (context, _) {
                final cameras = scope.store.cameras;
                return ListView(
                  key: const Key('cameras-list'),
                  padding: const EdgeInsets.only(top: 8),
                  children: [
                    if (cameras.isEmpty)
                      const _EmptyCameras()
                    else ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                        child: Text(
                          Strings.camerasHeading,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                      for (final c in cameras)
                        _CameraCard(
                          key: ValueKey(c.id),
                          camera: c,
                          scope: scope,
                          onOpen: () =>
                              _push(ExposureScreen(scope: scope, camera: c)),
                          onEdit: () =>
                              _push(DesignerScreen(scope: scope, camera: c)),
                          onDelete: () => _delete(c),
                        ),
                    ],
                    banner,
                  ],
                );
              },
            ),
      bottomNavigationBar: ListenableBuilder(
        listenable: scope.store,
        builder: (context, _) => PinnedBar(
          message: _full ? Strings.camerasFull : null,
          child: FilledButton.icon(
            key: const Key('design-camera'),
            onPressed: _full ? null : () => _push(DesignerScreen(scope: scope)),
            icon: const Icon(Icons.add),
            label: const Text(Strings.designCamera),
          ),
        ),
      ),
    );
  }
}

class _EmptyCameras extends StatelessWidget {
  const _EmptyCameras();

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
      child: Column(
        children: [
          Image.asset(
            'assets/images/empty_cameras.png',
            width: 120,
            height: 120,
            excludeFromSemantics: true,
          ),
          const SizedBox(height: 16),
          Text(
            Strings.emptyCamerasTitle,
            style: t.titleLarge,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 8),
          Text(
            Strings.emptyCamerasBody,
            style: t.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}

class _CameraCard extends StatelessWidget {
  const _CameraCard({
    super.key,
    required this.camera,
    required this.scope,
    required this.onOpen,
    required this.onEdit,
    required this.onDelete,
  });

  final Camera camera;
  final AppScope scope;
  final VoidCallback onOpen;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final result = camera.input.compute(scope.content.drillSizes);
    final format = scope.content.format(camera.formatId);
    final formatLabel = format.isCustom
        ? '${camera.widthMm.round()}×${camera.heightMm.round()}'
        : format.label;
    final warnings = result.warnings;
    final badge = warnings.contains(CoverageWarning.cutsCorners)
        ? Strings.coverageCut
        : warnings.contains(CoverageWarning.strongVignetting)
        ? Strings.coverageVignetting
        : Strings.coverageOk;
    final t = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        key: Key('camera-${camera.id}'),
        borderRadius: BorderRadius.circular(12),
        onTap: onOpen,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(camera.name, style: t.titleMedium),
                    const SizedBox(height: 4),
                    Text(Strings.cameraLine(formatLabel, camera.focalMm)),
                    Text(Strings.holeLine(result.diameterMm, result.fNumber)),
                    const SizedBox(height: 6),
                    Pill(text: badge, warn: warnings.isNotEmpty),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                key: Key('camera-menu-${camera.id}'),
                onSelected: (v) => v == 'edit' ? onEdit() : onDelete(),
                itemBuilder: (_) => const [
                  PopupMenuItem(value: 'edit', child: Text(Strings.edit)),
                  PopupMenuItem(value: 'delete', child: Text(Strings.delete)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

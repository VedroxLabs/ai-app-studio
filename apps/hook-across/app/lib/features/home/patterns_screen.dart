import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_config.dart';
import '../../app/app_scope.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../detect/detect_screen.dart';
import '../glossary/glossary_screen.dart';
import '../result/result_screen.dart';
import '../settings/settings_screen.dart';
import '../storage/saved_pattern.dart';

class PatternsScreen extends StatefulWidget {
  const PatternsScreen({super.key, required this.scope});

  final AppScope scope;

  @override
  State<PatternsScreen> createState() => _PatternsScreenState();
}

class _PatternsScreenState extends State<PatternsScreen> {
  final _bannerKey = GlobalKey(debugLabel: 'patterns-banner');
  StreamSubscription<void>? _shareSub;
  late final AppLifecycleListener _lifecycle;

  AppScope get scope => widget.scope;

  @override
  void initState() {
    super.initState();
    scope.services.analytics.logScreen('patterns');
    _shareSub = scope.share.pendingTextReady.listen((_) => _takeShared());
    // Pick up patterns saved or deleted by another instance meanwhile.
    _lifecycle = AppLifecycleListener(onResume: scope.store.refresh);
    _takeShared();
  }

  @override
  void dispose() {
    _shareSub?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  /// Text shared from another app opens Detect, prefilled.
  Future<void> _takeShared() async {
    final text = await scope.share.takePendingText();
    if (text == null || !mounted) return;
    final nav = Navigator.of(context);
    // Not a natural break: no interstitial for the Result popped here.
    scope.adBreaks.withoutBreak(() => nav.popUntil((r) => r.isFirst));
    _openDetect(text);
  }

  void _push(Widget screen) =>
      Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => screen));

  void _openDetect(String text) =>
      _push(DetectScreen(scope: scope, initialText: text));

  Future<void> _paste() async {
    String text = '';
    try {
      text = (await Clipboard.getData(Clipboard.kTextPlain))?.text ?? '';
    } catch (_) {
      // No clipboard: open Detect empty.
    }
    if (mounted) _openDetect(text);
  }

  Future<void> _example() async {
    final text = await DefaultAssetBundle.of(context)
        .loadString('assets/example_pattern.txt');
    if (mounted) _openDetect(text);
  }

  void _open(PatternSummary s) {
    final saved = scope.store.open(s.id);
    if (saved == null) return;
    _push(
      ResultScreen(
        scope: scope,
        conversion: saved.conversion,
        detection: saved.detection,
        savedId: saved.id,
      ),
    );
  }

  Future<void> _confirmDelete(PatternSummary s) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text(Strings.deleteTitle),
        content: const Text(Strings.deleteBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(Strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(Strings.delete),
          ),
        ],
      ),
    );
    if (ok ?? false) await scope.store.delete(s.id);
  }

  @override
  Widget build(BuildContext context) {
    final services = scope.services;
    // No ads in the first session. Patterns is built before StudioBootstrap
    // finishes, so the slot waits for ads readiness and reads the session
    // lazily. It sits at the end of the content, never under the pinned bar.
    // Global key: the same slot survives the switch between the empty state
    // and the list.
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
            tooltip: Strings.glossaryTitle,
            icon: const Icon(Icons.menu_book_outlined),
            onPressed: () => _push(GlossaryScreen(scope: scope)),
          ),
          IconButton(
            tooltip: Strings.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => _push(SettingsScreen(services: services)),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: scope.store,
        builder: (context, _) {
          final patterns = scope.store.patterns;
          final bottom = MediaQuery.paddingOf(context).bottom;
          if (patterns.isEmpty) {
            return _EmptyState(
              onExample: _example,
              banner: banner,
              bottom: bottom,
            );
          }
          // No horizontal list padding: the banner needs the full 320 dp
          // on a 320 dp phone. Cards carry their own side padding.
          return ListView(
            padding: EdgeInsets.fromLTRB(0, 12, 0, bottom),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(
                  Strings.patternsTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              for (final p in patterns)
                _PatternCard(
                  key: ValueKey(p.id),
                  summary: p,
                  onTap: () => _open(p),
                  onDelete: () => _confirmDelete(p),
                ),
              banner,
            ],
          );
        },
      ),
      // Pinned, not floating: nothing may ever sit over the banner.
      bottomNavigationBar: SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                16,
                ContentBanner.actionBarTopPadding,
                16,
                8,
              ),
              child: SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  key: const Key('paste-pattern'),
                  onPressed: _paste,
                  icon: const Icon(Icons.content_paste),
                  label: const Text(Strings.pastePattern),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.onExample,
    required this.banner,
    required this.bottom,
  });

  final VoidCallback onExample;
  final Widget banner;
  final double bottom;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    Widget step(int n, String label) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          CircleAvatar(
            radius: 14,
            backgroundColor: AppTheme.mint,
            foregroundColor: AppTheme.plum,
            child: Text(
              '$n',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
        ],
      ),
    );
    const side = EdgeInsets.symmetric(horizontal: 20);
    return ListView(
      padding: EdgeInsets.fromLTRB(0, 24, 0, bottom),
      children: [
        Padding(
          padding: side,
          child: Text(Strings.emptyTitle, style: text.headlineSmall),
        ),
        const SizedBox(height: 8),
        Padding(
          padding: side,
          child: Text(Strings.emptyBody, style: text.bodyLarge),
        ),
        const SizedBox(height: 20),
        Card(
          margin: side,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                step(1, Strings.emptyStep1),
                step(2, Strings.emptyStep2),
                step(3, Strings.emptyStep3),
                const SizedBox(height: 12),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton.icon(
                    key: const Key('try-example'),
                    onPressed: onExample,
                    icon: const Icon(Icons.play_circle_outline),
                    label: const Text(Strings.tryExample),
                  ),
                ),
              ],
            ),
          ),
        ),
        banner,
      ],
    );
  }
}

class _PatternCard extends StatelessWidget {
  const _PatternCard({
    super.key,
    required this.summary,
    required this.onTap,
    required this.onDelete,
  });

  final PatternSummary summary;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 4, 12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        summary.title,
                        style: Theme.of(context).textTheme.titleMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        runSpacing: 4,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          DecoratedBox(
                            decoration: BoxDecoration(
                              color: scheme.secondaryContainer,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              child: Text(
                                Strings.direction(summary.from),
                                style: TextStyle(
                                  color: scheme.onSecondaryContainer,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          Text(
                            Strings.date(summary.savedAt),
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: Strings.delete,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: onDelete,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

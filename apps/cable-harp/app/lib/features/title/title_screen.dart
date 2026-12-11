import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/game_context.dart';
import '../../app/strings.dart';
import '../../game/audio/melody_player.dart';
import '../../game/engine/melody.dart';
import '../../theme/ch_palette.dart';
import '../common/pixel_widgets.dart';
import '../map/bridge_map_screen.dart';
import '../melodies/melodies_screen.dart';
import '../play/play_screen.dart';
import '../settings/settings_screen.dart';

/// Screen 1. Halvard whistles the player's last melody (or a seeded
/// generated phrase). No ad in the first session; an in-content banner
/// afterwards, below the buttons with 32 dp clear space (ContentBanner).
class TitleScreen extends StatefulWidget {
  const TitleScreen({super.key, required this.ctx});

  final GameContext ctx;

  @override
  State<TitleScreen> createState() => _TitleScreenState();
}

class _TitleScreenState extends State<TitleScreen> {
  late final MelodyPlayer _whistle = MelodyPlayer(ctx.audio);

  GameContext get ctx => widget.ctx;

  @override
  void initState() {
    super.initState();
    _startWhistle();
  }

  @override
  void dispose() {
    _whistle.dispose();
    super.dispose();
  }

  /// The tune Halvard whistles: the last run's melody, else a phrase
  /// generated from today's date (never a quoted tune).
  Melody get whistleTune =>
      ctx.store.lastMelody ??
      Melody.seeded(DateTime.now().millisecondsSinceEpoch ~/ 86400000);

  void _startWhistle() =>
      _whistle.play(whistleTune, whistled: true, delay: 0.8);

  Future<void> _go(Widget screen) async {
    _whistle.stop();
    ctx.tick();
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    if (!mounted) return;
    setState(() {}); // stars, unlocks
    _startWhistle();
  }

  @override
  Widget build(BuildContext context) {
    final store = ctx.store;
    final long = store.longUnlocked;
    final next = store.nextSpan;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const PixelText(
                  'CABLE HARP',
                  key: Key('logo'),
                  scale: 5,
                  color: ChPalette.lampWhite,
                  shadow: ChPalette.fogBlue,
                ),
                const SizedBox(height: 8),
                Text(
                  Strings.tagline,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: ChPalette.cableSilver),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  key: const Key('play'),
                  icon: const Icon(Icons.play_arrow),
                  onPressed: () => _go(PlayScreen.span(ctx: ctx, id: next)),
                  label: Text('${Strings.play} · ${Strings.spanTitle(next)}'),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    OutlinedButton.icon(
                      key: const Key('bridge-map'),
                      icon: const Icon(Icons.map_outlined),
                      onPressed: () => _go(BridgeMapScreen(ctx: ctx)),
                      label: const Text(Strings.bridgeMap),
                    ),
                    OutlinedButton.icon(
                      key: const Key('melodies'),
                      icon: const Icon(Icons.library_music_outlined),
                      onPressed: () => _go(MelodiesScreen(ctx: ctx)),
                      label: const Text(Strings.melodies),
                    ),
                    Tooltip(
                      message: long ? Strings.longSpan : Strings.longSpanLocked,
                      child: OutlinedButton.icon(
                        key: const Key('long-span'),
                        icon: Icon(long ? Icons.all_inclusive : Icons.lock),
                        onPressed: long
                            ? () => _go(PlayScreen.long(ctx: ctx))
                            : null,
                        label: const Text(Strings.longSpan),
                      ),
                    ),
                    OutlinedButton.icon(
                      key: const Key('settings'),
                      icon: const Icon(Icons.settings),
                      onPressed: () => _go(SettingsScreen(ctx: ctx)),
                      label: const Text(Strings.settings),
                    ),
                  ],
                ),
                if (!long) ...[
                  const SizedBox(height: 8),
                  Text(
                    Strings.longSpanLocked,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: ChPalette.greyLight),
                  ),
                ],
                ContentBanner(
                  ads: ctx.services.ads,
                  session: ctx.services.session,
                  hideInFirstSession: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

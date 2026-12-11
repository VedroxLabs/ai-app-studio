import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/game_context.dart';
import '../../app/strings.dart';
import '../../theme/ft_palette.dart';
import '../common/pixel_widgets.dart';
import '../map/district_map_screen.dart';
import '../play/play_screen.dart';
import '../settings/settings_screen.dart';

/// Screen 1. No ad in the first session; an in-content banner afterwards,
/// below the buttons with 32 dp clear space (ContentBanner).
class TitleScreen extends StatefulWidget {
  const TitleScreen({super.key, required this.ctx});

  final GameContext ctx;

  @override
  State<TitleScreen> createState() => _TitleScreenState();
}

class _TitleScreenState extends State<TitleScreen> {
  GameContext get ctx => widget.ctx;

  Future<void> _go(Widget screen) async {
    ctx.tick();
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    if (mounted) setState(() {}); // stars, unlocks
  }

  @override
  Widget build(BuildContext context) {
    final store = ctx.store;
    final daily = store.dailyUnlocked;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Wrap(
                  alignment: WrapAlignment.center,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 20,
                  runSpacing: 8,
                  children: [
                    PixelText(
                      'FLYAWAY TICKET',
                      key: Key('logo'),
                      scale: 5,
                      color: FtPalette.ticketPink,
                      shadow: FtPalette.ink,
                    ),
                    _TiltedTicket(),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  Strings.tagline,
                  key: const Key('tagline'),
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: FtPalette.lampCream),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  key: const Key('chase'),
                  icon: const Icon(Icons.play_arrow),
                  onPressed: () =>
                      _go(PlayScreen.chase(ctx: ctx, id: store.nextChase)),
                  label: Text(
                    '${Strings.chase} · ${Strings.chaseTitle(store.nextChase)}',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    OutlinedButton.icon(
                      key: const Key('district-map'),
                      icon: const Icon(Icons.map),
                      onPressed: () => _go(DistrictMapScreen(ctx: ctx)),
                      label: const Text(Strings.districtMap),
                    ),
                    if (daily)
                      OutlinedButton.icon(
                        key: const Key('daily'),
                        icon: const Icon(Icons.air),
                        onPressed: () => _go(PlayScreen.daily(ctx: ctx)),
                        label: const Text(Strings.dailyWind),
                      ),
                    OutlinedButton.icon(
                      key: const Key('settings'),
                      icon: const Icon(Icons.settings),
                      onPressed: () => _go(SettingsScreen(ctx: ctx)),
                      label: const Text(Strings.settings),
                    ),
                  ],
                ),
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

/// The title's ticket art, tilted. Transform.rotate paints outside its
/// layout box, so this reserves the rotated card's full bounds: when the
/// Wrap puts the ticket on its own line (narrow phones such as 731 dp) its
/// corners no longer reach into the tagline.
class _TiltedTicket extends StatelessWidget {
  const _TiltedTicket();

  static const double _angle = -0.25;
  static const double _scale = 2;

  @override
  Widget build(BuildContext context) {
    final c = math.cos(_angle).abs();
    final s = math.sin(_angle).abs();
    const w = 64 * _scale, h = 28 * _scale;
    return SizedBox(
      key: const Key('ticket-art'),
      width: w * c + h * s,
      height: w * s + h * c,
      child: Center(
        child: Transform.rotate(
          angle: _angle,
          child: const TicketCard(scale: _scale),
        ),
      ),
    );
  }
}

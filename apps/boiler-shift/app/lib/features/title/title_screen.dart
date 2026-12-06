import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/game_context.dart';
import '../../app/strings.dart';
import '../../theme/bs_palette.dart';
import '../common/pixel_widgets.dart';
import '../play/play_screen.dart';
import '../settings/settings_screen.dart';
import '../shifts/shift_select_screen.dart';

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
    final overtime = store.overtimeUnlocked;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const PixelText(
                  'BOILER SHIFT',
                  key: Key('logo'),
                  scale: 5,
                  color: BsPalette.copper,
                  shadow: BsPalette.copperDark,
                ),
                const SizedBox(height: 8),
                Text(
                  Strings.tagline,
                  style: Theme.of(context).textTheme.bodyMedium
                      ?.copyWith(color: BsPalette.ash),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  key: const Key('clock-in'),
                  icon: const Icon(Icons.play_arrow),
                  onPressed: () =>
                      _go(PlayScreen.shift(ctx: ctx, id: store.nextShift)),
                  label: Text(
                    '${Strings.clockIn} · ${Strings.shiftTitle(store.nextShift)}',
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: 12,
                  runSpacing: 12,
                  children: [
                    OutlinedButton(
                      key: const Key('shifts'),
                      onPressed: () => _go(ShiftSelectScreen(ctx: ctx)),
                      child: const Text(Strings.shifts),
                    ),
                    Tooltip(
                      message: overtime
                          ? Strings.overtime
                          : Strings.overtimeLocked,
                      child: OutlinedButton.icon(
                        key: const Key('overtime'),
                        icon: Icon(overtime ? Icons.timer : Icons.lock),
                        onPressed: overtime
                            ? () => _go(PlayScreen.overtime(ctx: ctx))
                            : null,
                        label: const Text(Strings.overtime),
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
                if (!overtime) ...[
                  const SizedBox(height: 8),
                  Text(
                    Strings.overtimeLocked,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: BsPalette.ash),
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

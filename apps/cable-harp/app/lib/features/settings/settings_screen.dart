import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_config.dart';
import '../../app/game_context.dart';
import '../../app/strings.dart';
import '../../game/audio/game_audio.dart';
import '../../game/engine/modes.dart';
import '../progress/progress_store.dart';

/// Screen 6: Music, SFX, beat offset (with tap-along calibration),
/// haptics, reset, the studio compliance tiles (privacy policy, privacy
/// options, licences) and credits. No ads.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.ctx});

  final GameContext ctx;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  GameContext get ctx => widget.ctx;

  Future<void> _toggle(Future<void> Function(bool) set, bool v) async {
    await set(v);
    if (mounted) setState(() {});
  }

  Future<void> _reset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text(Strings.resetConfirmTitle),
        content: const Text(Strings.resetConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text(Strings.cancel),
          ),
          FilledButton(
            key: const Key('confirm-reset'),
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text(Strings.reset),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ctx.store.resetProgress();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text(Strings.progressReset)));
    setState(() {});
  }

  Future<void> _calibrate() async {
    final ms = await showDialog<int>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CalibrationDialog(audio: ctx.audio),
    );
    if (!mounted) return;
    if (ms == null) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(Strings.calibrateFailed)));
      return;
    }
    await ctx.store.setBeatOffsetMs(ms);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(Strings.calibrated(ctx.store.beatOffsetMs))),
    );
    setState(() {});
  }

  void _credits() => showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      key: const Key('credits'),
      title: const Text(Strings.credits),
      content: const SingleChildScrollView(child: Text(Strings.creditsBody)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(c).pop(),
          child: const Text(Strings.close),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = ctx.store;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.settings)),
      body: SafeArea(
        top: false,
        child: ListView(
          children: [
            SwitchListTile(
              key: const Key('set-music'),
              secondary: const Icon(Icons.music_note),
              title: const Text(Strings.music),
              value: s.music,
              onChanged: (v) {
                _toggle(s.setMusic, v);
                if (!v) ctx.audio.stopMusic();
              },
            ),
            SwitchListTile(
              key: const Key('set-sfx'),
              secondary: const Icon(Icons.volume_up),
              title: const Text(Strings.sfx),
              value: s.sfx,
              onChanged: (v) => _toggle(s.setSfx, v),
            ),
            ListTile(
              leading: const Icon(Icons.av_timer),
              title: const Text(Strings.beatOffset),
              trailing: Text(
                Strings.beatOffsetValue(s.beatOffsetMs),
                key: const Key('offset-value'),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Slider(
                key: const Key('set-offset'),
                min: ProgressStore.minOffsetMs.toDouble(),
                max: ProgressStore.maxOffsetMs.toDouble(),
                divisions: 40,
                value: s.beatOffsetMs.toDouble(),
                label: Strings.beatOffsetValue(s.beatOffsetMs),
                onChanged: (v) async {
                  await s.setBeatOffsetMs(v.round());
                  if (mounted) setState(() {});
                },
              ),
            ),
            ListTile(
              key: const Key('calibrate'),
              leading: const Icon(Icons.touch_app),
              title: const Text(Strings.calibrate),
              onTap: _calibrate,
            ),
            SwitchListTile(
              key: const Key('set-haptics'),
              secondary: const Icon(Icons.vibration),
              title: const Text(Strings.haptics),
              value: s.haptics,
              onChanged: (v) => _toggle(s.setHaptics, v),
            ),
            ListTile(
              key: const Key('reset-progress'),
              leading: const Icon(Icons.restart_alt),
              title: const Text(Strings.resetProgress),
              onTap: _reset,
            ),
            const Divider(),
            StudioSettingsTiles(
              services: ctx.services,
              appName: AppConfig.appName,
            ),
            ListTile(
              key: const Key('credits-tile'),
              leading: const Icon(Icons.info_outline),
              title: const Text(Strings.credits),
              onTap: _credits,
            ),
          ],
        ),
      ),
    );
  }
}

/// Tap-along calibration: eight ticks at 92 BPM; the median of tap minus
/// nearest tick becomes the beat offset (ms, clamped to ±100). Pops null
/// if fewer than four taps landed.
class CalibrationDialog extends StatefulWidget {
  const CalibrationDialog({super.key, required this.audio});

  final GameAudio audio;

  static const int ticks = 8;
  static const Duration lead = Duration(milliseconds: 800);

  /// Median offset (ms) of [taps] against [tickTimes] (both ms).
  static int? offsetFrom(List<int> tickTimes, List<int> taps) {
    final beat = (ScaleMode.pentatonic.beatSeconds * 1000).round();
    final diffs = <int>[];
    for (final t in taps) {
      var best = 1 << 30;
      for (final k in tickTimes) {
        if ((t - k).abs() < best.abs()) best = t - k;
      }
      if (best.abs() <= beat ~/ 2) diffs.add(best);
    }
    if (diffs.length < 4) return null;
    diffs.sort();
    final m = diffs[diffs.length ~/ 2];
    return m.clamp(ProgressStore.minOffsetMs, ProgressStore.maxOffsetMs);
  }

  @override
  State<CalibrationDialog> createState() => _CalibrationDialogState();
}

class _CalibrationDialogState extends State<CalibrationDialog> {
  final Stopwatch _clock = Stopwatch();
  final List<int> _ticks = [];
  final List<int> _taps = [];
  Timer? _timer;
  int _count = 0;

  @override
  void initState() {
    super.initState();
    _clock.start();
    _timer = Timer(CalibrationDialog.lead, _startTicks);
  }

  void _startTicks() {
    final beat = Duration(
      milliseconds: (ScaleMode.pentatonic.beatSeconds * 1000).round(),
    );
    _tick();
    _timer = Timer.periodic(beat, (t) {
      if (_count >= CalibrationDialog.ticks) {
        t.cancel();
        _timer = Timer(beat, _done);
        return;
      }
      _tick();
    });
  }

  void _tick() {
    _ticks.add(_clock.elapsedMilliseconds);
    widget.audio.play(Sfx.calibTick);
    if (mounted) setState(() => _count++);
  }

  void _done() {
    if (!mounted) return;
    Navigator.of(context).pop(CalibrationDialog.offsetFrom(_ticks, _taps));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      key: const Key('calibration'),
      title: const Text(Strings.calibrate),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(Strings.calibrateBody),
          const SizedBox(height: 16),
          Text('$_count / ${CalibrationDialog.ticks}'),
          const SizedBox(height: 16),
          SizedBox(
            width: 160,
            height: 64,
            child: FilledButton(
              key: const Key('calib-tap'),
              onPressed: () => _taps.add(_clock.elapsedMilliseconds),
              child: const Text(Strings.tap),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text(Strings.cancel),
        ),
      ],
    );
  }
}

import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../theme/ml_palette.dart';
import '../detail/batch_detail_screen.dart';
import '../engine/batch.dart';
import '../engine/clip.dart';
import '../engine/limits.dart';
import '../engine/numbers.dart';
import 'clip_stopwatch.dart';

/// Fixer exhaustion from clip tests. No ads, never on the stopwatch.
class ClipTestScreen extends StatefulWidget {
  const ClipTestScreen({
    super.key,
    required this.scope,
    required this.batch,
    required this.visit,
  });

  final AppScope scope;
  final Batch batch;
  final DetailVisit visit;

  @override
  State<ClipTestScreen> createState() => _ClipTestScreenState();
}

class _ClipTestScreenState extends State<ClipTestScreen> {
  late final ClipStopwatch _watch = ClipStopwatch(widget.scope.monotonic);
  late int _multiplier = widget.scope.settings.clipMultiplier;
  final _typed = TextEditingController();
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    widget.scope.services.analytics.logScreen('clip_test');
    _typed.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _tick?.cancel();
    _typed.dispose();
    super.dispose();
  }

  void _startStop() {
    setState(() {
      if (_watch.running) {
        _watch.stop();
        _tick?.cancel();
      } else {
        _typed.clear();
        _watch.start();
        // Repaint only; the value always comes from the clock.
        _tick = Timer.periodic(
          const Duration(milliseconds: 100),
          (_) => setState(() {}),
        );
      }
    });
  }

  void _clear() {
    _tick?.cancel();
    setState(_watch.clear);
  }

  String? get _typedError {
    final t = _typed.text.trim();
    if (t.isEmpty) return null;
    final v = parseScaled(t, 1);
    if (v == null || v < Limits.minClipTenths || v > Limits.maxClipTenths) {
      return Strings.rangeDecimal(
        formatScaled(Limits.minClipTenths, 1),
        formatScaled(Limits.maxClipTenths, 1),
      );
    }
    return null;
  }

  /// The clearing time to save, in tenths, or null.
  int? get _candidate {
    if (_typed.text.trim().isNotEmpty) {
      return _typedError == null ? parseScaled(_typed.text, 1) : null;
    }
    if (_watch.running) return null;
    final t = _watch.tenths;
    return t >= Limits.minClipTenths && t <= Limits.maxClipTenths ? t : null;
  }

  Future<void> _save(int tenths) async {
    final b = widget.batch;
    b.clips.add(
      ClipTest(
        at: widget.scope.clock(),
        clearTenths: tenths,
        multiplierTenths: _multiplier,
      ),
    );
    await widget.scope.store.update(b);
    widget.visit.saved = true;
    _typed.clear();
    _clear();
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final scheme = Theme.of(context).colorScheme;
    final b = widget.batch;
    final fresh = b.freshClip;
    final candidate = _candidate;
    final full = b.clips.length >= Limits.maxClipTestsPerBatch;
    final shown = _typed.text.trim().isNotEmpty && candidate != null
        ? candidate
        : _watch.tenths;
    return Scaffold(
      appBar: AppBar(title: Text('${Strings.clipTitle} · ${b.label}')),
      body: SafeArea(
        top: false,
        child: ListView(
          key: const Key('clip-list'),
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
          children: [
            Center(
              child: Text(
                Strings.seconds(shown),
                key: const Key('clip-display'),
                style: text.displayMedium?.copyWith(color: MlPalette.deepTeal),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: FilledButton(
                    key: const Key('clip-start'),
                    onPressed: _startStop,
                    child: Text(_watch.running ? Strings.stop : Strings.start),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton(
                    key: const Key('clip-clear'),
                    onPressed: _clear,
                    child: const Text(Strings.clear),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            TextField(
              key: const Key('clip-typed'),
              controller: _typed,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: Strings.typedSeconds,
                suffixText: Strings.unitSeconds,
                errorText: _typedError,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Text(Strings.multiplierLabel, style: text.labelLarge),
            const SizedBox(height: 4),
            SegmentedButton<int>(
              key: const Key('mult'),
              segments: [
                for (final m in ClipRule.multipliers)
                  ButtonSegment(
                    value: m,
                    label: Text(Strings.multiplier(m), key: Key('mult-$m')),
                  ),
              ],
              selected: {_multiplier},
              showSelectedIcon: false,
              onSelectionChanged: (s) => setState(() => _multiplier = s.first),
            ),
            const SizedBox(height: 12),
            if (candidate != null) ...[
              Text(
                Strings.fixFor(ClipRule.fixSeconds(candidate, _multiplier)),
                key: const Key('clip-result'),
                style: text.headlineSmall,
              ),
              if (fresh != null)
                Text(
                  ClipRule.exhausted(candidate, fresh.clearTenths)
                      ? '${Strings.timesFresh(ClipRule.ratio(candidate, fresh.clearTenths))}'
                            ' · ${Strings.exhausted}'
                      : Strings.timesFresh(
                          ClipRule.ratio(candidate, fresh.clearTenths),
                        ),
                  key: const Key('clip-ratio'),
                  style: text.bodyLarge,
                ),
            ],
            if (full)
              Text(Strings.clipLimit, style: TextStyle(color: scheme.error)),
            const SizedBox(height: 8),
            FilledButton(
              key: const Key('save-clip'),
              onPressed: candidate == null || full
                  ? null
                  : () => _save(candidate),
              child: const Text(Strings.saveClip),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Text(Strings.clipHistory, style: text.titleSmall),
                ),
                if (b.fixerExhausted)
                  Container(
                    key: const Key('exhausted-chip'),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.dumpRedBrown,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      Strings.exhausted,
                      style: text.labelMedium?.copyWith(color: Colors.white),
                    ),
                  ),
              ],
            ),
            if (b.clips.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 4),
                child: Text(Strings.noClips),
              ),
            for (var i = b.clips.length - 1; i >= 0; i--)
              ListTile(
                key: Key('clip-row-$i'),
                contentPadding: EdgeInsets.zero,
                title: Text(
                  '${Strings.seconds(b.clips[i].clearTenths)} · '
                  '${i == 0 ? Strings.freshMark : Strings.timesFresh(ClipRule.ratio(b.clips[i].clearTenths, fresh!.clearTenths))}',
                ),
                subtitle: Text(
                  '${Strings.date(b.clips[i].at)} · '
                  '${Strings.fixFor(b.clips[i].fixSeconds)} '
                  '(${Strings.multiplier(b.clips[i].multiplierTenths)})',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

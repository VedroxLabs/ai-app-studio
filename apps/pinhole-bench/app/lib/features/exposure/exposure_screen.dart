import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/strings.dart';
import '../common/widgets.dart';
import '../countdown/countdown_screen.dart';
import '../engine/exposure.dart';
import '../engine/reciprocity.dart';
import '../engine/time_format.dart';
import '../storage/app_store.dart';
import '../storage/models.dart';

/// Meter transfer for one saved camera. Only reachable from a camera card
/// [B2]; it cannot be built without a [Camera]. No ads on this screen.
class ExposureScreen extends StatefulWidget {
  const ExposureScreen({super.key, required this.scope, required this.camera});

  final AppScope scope;
  final Camera camera;

  @override
  State<ExposureScreen> createState() => _ExposureScreenState();
}

class _ExposureScreenState extends State<ExposureScreen> {
  String? _filmId;
  double _aperture = 16;
  final _time = TextEditingController();
  final _iso = TextEditingController(text: '100');
  String? _message;
  bool _messageIsError = false;

  AppScope get scope => widget.scope;

  @override
  void dispose() {
    _time.dispose();
    _iso.dispose();
    super.dispose();
  }

  Film? get _film => _filmId == null ? null : scope.store.film(_filmId!);

  double? get _meterSeconds {
    final v = parseSeconds(_time.text);
    if (v == null) return null;
    if (v < minMeterSeconds * 0.999 || v > maxMeterSeconds) return null;
    return v;
  }

  String? get _timeError => _time.text.trim().isEmpty || _meterSeconds != null
      ? null
      : Strings.meterTimeRange;

  int? get _isoValue {
    final v = int.tryParse(_iso.text.trim());
    if (v == null || v < minIso || v > maxIso) return null;
    return v;
  }

  void _pickFilm(String? id) {
    setState(() {
      _filmId = id;
      final f = _film;
      if (f != null) _iso.text = f.iso.toString();
      _message = null;
    });
  }

  void _pickLight(LightRow row) {
    final iso = _isoValue;
    if (iso == null) return;
    setState(() {
      _aperture = 16;
      _time.text = formatMeterTime(row.secondsAtF16(iso));
      _message = null;
    });
  }

  Future<void> _pickTime() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (context) => SafeArea(
        child: ListView(
          children: [
            for (final label in meterTimeLabels)
              ListTile(
                title: Text('$label s'),
                onTap: () => Navigator.of(context).pop(label),
              ),
          ],
        ),
      ),
    );
    if (picked != null) {
      setState(() {
        _time.text = picked;
        _message = null;
      });
    }
  }

  Future<void> _add(double seconds) async {
    final store = scope.store;
    final frame = Frame(
      id: store.newId(),
      cameraName: widget.camera.name,
      filmName: _film?.name ?? '',
      seconds: seconds,
    );
    try {
      await store.saveFrame(frame);
    } on LimitReached {
      setState(() {
        _message = Strings.queueFull;
        _messageIsError = true;
      });
      return;
    }
    setState(() {
      _message = Strings.added;
      _messageIsError = false;
    });
  }

  void _openCountdown() => Navigator.of(context).push(
    MaterialPageRoute<void>(builder: (_) => CountdownScreen(scope: scope)),
  );

  @override
  Widget build(BuildContext context) {
    final camera = widget.camera;
    final n = camera.fNumberValue;
    final meter = _meterSeconds;
    final tp = meter == null
        ? null
        : transferTime(
            meterSeconds: meter,
            meterAperture: _aperture,
            pinholeFNumber: n,
          );
    final film = _film;
    final corrected = tp == null
        ? null
        : (film?.reciprocity ?? const Reciprocity.none()).correct(tp);
    // Over 30 days (or an overflowing table) cannot be timed (QA D1, D2).
    final timeable = corrected != null && isTimeable(corrected.seconds);
    final t = Theme.of(context).textTheme;
    const gap = SizedBox(height: 16);
    return Scaffold(
      appBar: AppBar(
        title: const Text(Strings.exposureTitle),
        actions: [
          IconButton(
            key: const Key('open-countdown'),
            tooltip: Strings.openCountdown,
            icon: const Icon(Icons.timer_outlined),
            onPressed: _openCountdown,
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: scope.store,
        builder: (context, _) {
          final films = scope.store.films;
          if (_filmId != null && film == null) _filmId = null;
          return ListView(
            key: const Key('exposure-list'),
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            children: [
              Text(
                Strings.cameraSummary(camera.name, n),
                key: const Key('camera-summary'),
                style: t.titleMedium,
              ),
              gap,
              DropdownButtonFormField<String?>(
                key: const Key('film'),
                initialValue: _filmId,
                isExpanded: true,
                decoration: const InputDecoration(labelText: Strings.filmLabel),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text(Strings.noFilm),
                  ),
                  for (final f in films)
                    DropdownMenuItem<String?>(
                      value: f.id,
                      child: Text(f.name, overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: _pickFilm,
              ),
              gap,
              Text(Strings.meterHeading, style: t.titleSmall),
              const SizedBox(height: 4),
              Text(Strings.meterHint, style: t.bodySmall),
              gap,
              DropdownButtonFormField<double>(
                key: const Key('meter-aperture'),
                initialValue: _aperture,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: Strings.meterAperture,
                ),
                items: [
                  for (final a in meterApertures)
                    DropdownMenuItem(
                      value: a,
                      child: Text('f/${formatNumber(a, 1)}'),
                    ),
                ],
                onChanged: (v) => setState(() {
                  _aperture = v ?? _aperture;
                  _message = null;
                }),
              ),
              gap,
              TextField(
                key: const Key('meter-time'),
                controller: _time,
                keyboardType: TextInputType.text,
                onChanged: (_) => setState(() => _message = null),
                decoration: InputDecoration(
                  labelText: Strings.meterTime,
                  hintText: Strings.meterTimeHint,
                  errorText: _timeError,
                  errorMaxLines: 2,
                  suffixIcon: IconButton(
                    key: const Key('pick-time'),
                    tooltip: Strings.pickTime,
                    icon: const Icon(Icons.list),
                    onPressed: _pickTime,
                  ),
                ),
              ),
              gap,
              _LightList(
                iso: _iso,
                isoValid: _isoValue != null,
                onIsoChanged: () => setState(() {}),
                onPick: _pickLight,
              ),
              gap,
              _ResultCard(tp: tp, corrected: corrected),
              gap,
              if (_message != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Text(
                    _message!,
                    key: const Key('exposure-message'),
                    style: _messageIsError
                        ? TextStyle(color: Theme.of(context).colorScheme.error)
                        : null,
                  ),
                ),
              FilledButton.icon(
                key: const Key('add-to-countdown'),
                onPressed: timeable ? () => _add(corrected.seconds) : null,
                icon: const Icon(Icons.playlist_add),
                label: const Text(Strings.addToCountdown),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                key: const Key('go-countdown'),
                onPressed: _openCountdown,
                icon: const Icon(Icons.timer_outlined),
                label: const Text(Strings.openCountdown),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// "No meter? pick light": a plain text list (Sunny 16 rows), no pictures
/// [B5].
class _LightList extends StatelessWidget {
  const _LightList({
    required this.iso,
    required this.isoValid,
    required this.onIsoChanged,
    required this.onPick,
  });

  final TextEditingController iso;
  final bool isoValid;
  final VoidCallback onIsoChanged;
  final ValueChanged<LightRow> onPick;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: ExpansionTile(
        key: const Key('no-meter'),
        title: const Text(Strings.noMeter),
        shape: const Border(),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
        children: [
          TextField(
            key: const Key('light-iso'),
            controller: iso,
            keyboardType: TextInputType.number,
            onChanged: (_) => onIsoChanged(),
            decoration: InputDecoration(
              labelText: Strings.isoLabel,
              errorText: isoValid ? null : Strings.range(minIso, maxIso),
            ),
          ),
          const SizedBox(height: 8),
          for (final row in lightRows)
            ListTile(
              key: Key('light-${row.id}'),
              contentPadding: EdgeInsets.zero,
              enabled: isoValid,
              title: Text(Strings.lightRow(row.id)),
              subtitle: Text(Strings.lightRowValue(row.aperture)),
              onTap: () => onPick(row),
            ),
        ],
      ),
    );
  }
}

class _ResultCard extends StatelessWidget {
  const _ResultCard({required this.tp, required this.corrected});

  static String _show(double? s) => s == null
      ? '–'
      : isTimeable(s)
      ? formatExposure(s)
      : Strings.tooLongShort;

  final double? tp;
  final Corrected? corrected;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final c = corrected;
    return Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(Strings.resultHeading, style: t.titleMedium),
            const SizedBox(height: 8),
            ValueRow(
              label: Strings.pinholeTime,
              value: _show(tp),
              valueKey: const Key('pinhole-time'),
            ),
            ValueRow(
              label: Strings.correctedTime,
              value: _show(c?.seconds),
              valueKey: const Key('corrected-time'),
              emphasis: true,
            ),
            if (c != null && !isTimeable(c.seconds)) ...[
              const SizedBox(height: 8),
              Text(
                Strings.tooLong,
                key: const Key('too-long'),
                style: t.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
            ] else if (c != null && c.extrapolated) ...[
              const SizedBox(height: 8),
              const Align(
                alignment: Alignment.centerLeft,
                child: Pill(
                  key: Key('extrapolated'),
                  text: Strings.extrapolated,
                  warn: true,
                ),
              ),
              const SizedBox(height: 4),
              Text(Strings.extrapolatedNote, style: t.bodySmall),
            ],
          ],
        ),
      ),
    );
  }
}

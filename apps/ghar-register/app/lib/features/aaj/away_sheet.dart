import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../register/day.dart';
import 'aaj_screen.dart';

/// Screen 4, Away (uniqueness U2): pause the ticked vendors for every date
/// in a range with one "Mark" action, then offer undo. No ads.
Future<void> showAwaySheet(BuildContext context) {
  final messengerContext = context;
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => AwaySheet(parentContext: messengerContext),
  );
}

class AwaySheet extends StatefulWidget {
  const AwaySheet({super.key, required this.parentContext});

  /// Where the undo snackbar is shown after the sheet closes.
  final BuildContext parentContext;

  @override
  State<AwaySheet> createState() => _AwaySheetState();
}

class _AwaySheetState extends State<AwaySheet> {
  late Day _from;
  late Day _to;
  late Set<int> _ticked;
  bool _init = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_init) return;
    _init = true;
    final reg = AppScope.read(context).register;
    _from = reg.today.add(1);
    _to = reg.today.add(7);
    _ticked = {for (final v in reg.vendors) v.id};
  }

  Future<void> _pick(bool from) async {
    final reg = AppScope.read(context).register;
    final t = reg.today;
    final cur = from ? _from : _to;
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime(cur.year, cur.month, cur.day),
      firstDate: DateTime(
        t.year,
        t.month,
        t.day,
      ).subtract(const Duration(days: 62)),
      lastDate: DateTime(t.year + 1, t.month, t.day),
    );
    if (picked == null || !mounted) return;
    final d = Day.fromDateTime(picked);
    setState(() {
      if (from) {
        _from = d;
        if (_to.isBefore(d)) _to = d;
      } else {
        _to = d;
        if (d.isBefore(_from)) _from = d;
      }
    });
  }

  Future<void> _mark() async {
    final reg = AppScope.read(context).register;
    final undo = await reg.markRange(_ticked, _from, _to);
    if (!mounted) return;
    Navigator.of(context).pop();
    final parent = widget.parentContext;
    if (parent.mounted) showUndo(parent, reg, undo);
  }

  @override
  Widget build(BuildContext context) {
    final reg = AppScope.of(context).register;
    final s = context.s;
    final fmt = context.fmt;
    return SafeArea(
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.all(16),
        children: [
          Text(s.awayTitle, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          Text(s.awayHint),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                key: const Key('away-from'),
                onPressed: () => _pick(true),
                icon: const Icon(Icons.event),
                label: Text('${s.from}: ${fmt.dayMonth(_from)}'),
              ),
              OutlinedButton.icon(
                key: const Key('away-to'),
                onPressed: () => _pick(false),
                icon: const Icon(Icons.event),
                label: Text('${s.to}: ${fmt.dayMonth(_to)}'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final v in reg.vendors)
            CheckboxListTile(
              key: Key('away-vendor-${v.id}'),
              contentPadding: EdgeInsets.zero,
              value: _ticked.contains(v.id),
              title: Text(v.name),
              onChanged: (on) => setState(() {
                if (on ?? false) {
                  _ticked.add(v.id);
                } else {
                  _ticked.remove(v.id);
                }
              }),
            ),
          const SizedBox(height: 12),
          FilledButton(
            key: const Key('away-mark'),
            onPressed: _ticked.isEmpty ? null : _mark,
            child: Text(s.mark),
          ),
        ],
      ),
    );
  }
}

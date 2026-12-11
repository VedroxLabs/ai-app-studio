import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../theme/gr_palette.dart';
import '../register/day.dart';
import '../register/models.dart';

/// Screen 6 (secondary): one vendor's month as a Monday-first day grid.
/// Tap a day to change it. No ads.
class MonthScreen extends StatefulWidget {
  const MonthScreen({super.key, required this.vendorId, required this.month});

  final int vendorId;
  final Month month;

  @override
  State<MonthScreen> createState() => _MonthScreenState();
}

class _MonthScreenState extends State<MonthScreen> {
  late int _vendorId = widget.vendorId;
  late Month _month = widget.month;

  @override
  Widget build(BuildContext context) {
    final reg = AppScope.of(context).register;
    final s = context.s;
    final fmt = context.fmt;
    final v = reg.vendor(_vendorId);
    if (v == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text(s.noVendors)),
      );
    }
    final bill = reg.bill(v, _month);
    final days = Day.monthDays(_month.year, _month.month);
    final lead = days.first.weekday - 1;
    return Scaffold(
      appBar: AppBar(title: Text(s.monthView)),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          DropdownButton<int>(
            isExpanded: true,
            value: _vendorId,
            items: [
              for (final x in reg.vendors)
                DropdownMenuItem(value: x.id, child: Text(x.name)),
            ],
            onChanged: (id) => setState(() => _vendorId = id ?? _vendorId),
          ),
          Row(
            children: [
              IconButton(
                tooltip: s.previousMonth,
                onPressed: () => setState(() => _month = _month.previous),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  fmt.month(_month),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                tooltip: s.nextMonth,
                onPressed: () => setState(() => _month = _month.next),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 4,
            crossAxisSpacing: 4,
            childAspectRatio: 0.8,
            children: [
              for (var i = 0; i < 7; i++)
                Center(
                  child: FittedBox(
                    child: Text(
                      fmt.weekday(Day(2024, 1, 1 + i)),
                      style: const TextStyle(color: GrPalette.pencilGrey),
                    ),
                  ),
                ),
              for (var i = 0; i < lead; i++) const SizedBox.shrink(),
              for (final d in days) _cell(context, v, d),
            ],
          ),
          const SizedBox(height: 16),
          Text(
            '${s.registerTotal}: ${fmt.rupees(bill.total)}',
            key: const Key('month-total'),
            style: Theme.of(context).textTheme.titleMedium,
          ),
          Text(
            s.usualAndChanged(
              fmt.digits('${bill.usualDays}'),
              fmt.digits('${bill.changedDays}'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cell(BuildContext context, Vendor v, Day d) {
    final reg = AppScope.of(context).register;
    final fmt = context.fmt;
    final counted = reg.counts(v, d);
    final e = reg.entryOn(v.id, d);
    final Widget mark = !counted
        ? const SizedBox.shrink()
        : switch (e?.mark) {
            null => const Icon(Icons.check, color: GrPalette.tickGreen),
            DayMark.changed => Text(
              fmt.qty(e!.qty),
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            DayMark.absent => const Text('—'),
            DayMark.leave => const Text('छु'),
          };
    return InkWell(
      key: Key('cell-${d.day}'),
      onTap: counted ? () => _editDay(context, v, d) : null,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        decoration: BoxDecoration(
          color: counted ? GrPalette.paper : null,
          border: Border.all(color: GrPalette.ruleLine),
          borderRadius: BorderRadius.circular(8),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Padding(
            padding: const EdgeInsets.all(2),
            child: Column(
              children: [
                Text(
                  fmt.digits('${d.day}'),
                  style: const TextStyle(
                    fontSize: 13,
                    color: GrPalette.pencilGrey,
                  ),
                ),
                mark,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _editDay(BuildContext context, Vendor v, Day d) async {
    final reg = AppScope.read(context).register;
    final s = context.s;
    final fmt = context.fmt;
    final presence = v.shape == ServiceShape.presence;
    final step = reg.stepFor(v);
    await showModalBottomSheet<void>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setSheet) {
          final qty = reg.qtyOn(v, d);
          final mark = reg.entryOn(v.id, d)?.mark;
          return SafeArea(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  '${v.name} · ${fmt.dayMonth(d)}',
                  style: Theme.of(c).textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                if (!presence)
                  Row(
                    children: [
                      IconButton.outlined(
                        tooltip: s.less,
                        onPressed: qty <= 0
                            ? null
                            : () async {
                                await reg.setQty(v, d, qty - step);
                                setSheet(() {});
                              },
                        icon: const Icon(Icons.remove),
                      ),
                      Expanded(
                        child: Text(
                          '${fmt.qty(qty)} ${v.unit}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      IconButton.outlined(
                        tooltip: s.more,
                        onPressed: () async {
                          await reg.setQty(v, d, qty + step);
                          setSheet(() {});
                        },
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: Text(s.asUsual),
                      selected: mark == null,
                      onSelected: (_) async {
                        await reg.clearDay(v, d);
                        setSheet(() {});
                      },
                    ),
                    ChoiceChip(
                      label: Text(s.didntCome),
                      selected: mark == DayMark.absent,
                      onSelected: (_) async {
                        await reg.toggleMark(v, d, DayMark.absent);
                        setSheet(() {});
                      },
                    ),
                    ChoiceChip(
                      label: Text(s.leave),
                      selected: mark == DayMark.leave,
                      onSelected: (_) async {
                        await reg.toggleMark(v, d, DayMark.leave);
                        setSheet(() {});
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FilledButton(
                  onPressed: () => Navigator.pop(c),
                  child: Text(s.done),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

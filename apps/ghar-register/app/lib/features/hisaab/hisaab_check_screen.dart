import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../theme/gr_palette.dart';
import '../register/bill.dart';
import '../register/day.dart';
import '../register/models.dart';
import 'hisaab_card_screen.dart';

/// Screen 7, Hisaab check (uniqueness U1): register total, the vendor's
/// figure, the difference and the days that explain it. No ads while typing
/// (compliance GR-4).
class HisaabCheckScreen extends StatefulWidget {
  const HisaabCheckScreen({
    super.key,
    required this.vendorId,
    required this.month,
  });

  final int vendorId;
  final Month month;

  @override
  State<HisaabCheckScreen> createState() => _HisaabCheckScreenState();
}

class _HisaabCheckScreenState extends State<HisaabCheckScreen> {
  final _asked = TextEditingController();

  @override
  void initState() {
    super.initState();
    final prev = AppScope.read(context).register
        .settlement(widget.vendorId, widget.month);
    if (prev != null) _asked.text = prev.asked.round().toString();
    _asked.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _asked.dispose();
    super.dispose();
  }

  double? get _askedValue => double.tryParse(_asked.text.trim());

  Future<void> _settle(Vendor v, MonthBill bill) async {
    final reg = AppScope.read(context).register;
    final asked = _askedValue ?? bill.total.roundToDouble();
    await reg.settle(v, widget.month, asked);
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => HisaabCardScreen(vendorId: v.id, month: widget.month),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final reg = AppScope.of(context).register;
    final s = context.s;
    final fmt = context.fmt;
    final v = reg.vendor(widget.vendorId);
    if (v == null) return Scaffold(appBar: AppBar());
    final bill = reg.bill(v, widget.month);
    final asked = _askedValue;
    final check = asked == null ? null : HisaabCheck(bill, asked);
    final big = Theme.of(context).textTheme.headlineSmall
        ?.copyWith(fontWeight: FontWeight.w700);

    final lines = <(Day, String, double)>[
      for (final d in bill.nonUsual)
        (
          d.day,
          switch (d.mark!) {
            DayMark.changed => s.lineChanged(
              '${fmt.qty(d.qty)} ${v.unit}'.trim(),
            ),
            DayMark.absent =>
              d.freeLeave ? '${s.didntCome} · ${s.freeLeave}' : s.didntCome,
            DayMark.leave =>
              d.freeLeave ? '${s.leave} · ${s.freeLeave}' : s.leave,
          },
          d.effect,
        ),
      for (final r in bill.rateChanges)
        (
          r.from,
          s.lineRate(fmt.rate(r.oldRate), fmt.rate(r.newRate)),
          r.effect,
        ),
    ]..sort((a, b) => a.$1.compareTo(b.$1));

    return Scaffold(
      appBar: AppBar(title: Text(s.hisaabCheckTitle)),
      body: SafeArea(
        child: ListView(
          key: const Key('check-list'),
          padding: const EdgeInsets.all(16),
          children: [
            Text(
              '${v.name} · ${fmt.month(widget.month)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Text(s.registerTotal),
            Text(
              fmt.rupees(bill.total),
              key: const Key('register-total'),
              style: big,
            ),
            const SizedBox(height: 16),
            TextField(
              key: const Key('asked-field'),
              controller: _asked,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(fontSize: 22),
              decoration: InputDecoration(
                labelText: s.vendorAsks,
                prefixText: '₹ ',
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            if (check != null) ...[
              Text(s.difference),
              Text(
                check.matches
                    ? s.matches
                    : fmt.rupees(check.difference, signed: true),
                key: const Key('difference'),
                style: big?.copyWith(
                  color: check.matches
                      ? GrPalette.tickGreenText
                      : GrPalette.inkBlue,
                ),
              ),
              if (!check.matches)
                Text(
                  check.difference > 0 ? s.vendorAsksMore : s.vendorAsksLess,
                ),
              if (check.countedAllUsual)
                _Hint(key: const Key('hint-all-usual'), text: s.hintAllUsual),
              if (check.singleRateUsed case final r?)
                _Hint(
                  key: const Key('hint-single-rate'),
                  text: s.hintSingleRate(fmt.rate(r)),
                ),
              const SizedBox(height: 8),
            ],
            Text(
              lines.isEmpty ? s.noChangedDays : s.daysThatExplain,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            for (final l in lines)
              ListTile(
                key: Key('explain-${l.$1.day}'),
                contentPadding: EdgeInsets.zero,
                title: Text('${fmt.dayMonth(l.$1)} · ${l.$2}'),
                trailing: Text(
                  fmt.rupees(l.$3, signed: true),
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            const SizedBox(height: 24),
            FilledButton(
              key: const Key('settle'),
              onPressed: () => _settle(v, bill),
              child: Text(s.settle),
            ),
          ],
        ),
      ),
    );
  }
}

class _Hint extends StatelessWidget {
  const _Hint({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: GrPalette.paper,
        border: Border.all(color: GrPalette.marginRule),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_outline),
          const SizedBox(width: 8),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

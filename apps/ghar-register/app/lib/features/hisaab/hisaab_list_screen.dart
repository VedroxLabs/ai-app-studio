import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../theme/gr_palette.dart';
import '../register/day.dart';
import 'hisaab_check_screen.dart';

/// Month-end entry point: pick a month, then a vendor, to run the Hisaab
/// check. Shows the "months settled" streak. No ads.
class HisaabListScreen extends StatefulWidget {
  const HisaabListScreen({super.key});

  @override
  State<HisaabListScreen> createState() => _HisaabListScreenState();
}

class _HisaabListScreenState extends State<HisaabListScreen> {
  Month? _month;

  @override
  Widget build(BuildContext context) {
    final reg = AppScope.of(context).register;
    final s = context.s;
    final fmt = context.fmt;
    final today = reg.today;
    // Early in a month the bill to check is last month's.
    final month = _month ??= today.day <= 7
        ? Month.of(today).previous
        : Month.of(today);
    return Scaffold(
      appBar: AppBar(title: Text(s.hisaabTitle)),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          Row(
            children: [
              IconButton(
                key: const Key('hisaab-prev'),
                tooltip: s.previousMonth,
                onPressed: () => setState(() => _month = month.previous),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  fmt.month(month),
                  key: const Key('hisaab-month'),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              IconButton(
                key: const Key('hisaab-next'),
                tooltip: s.nextMonth,
                onPressed: () => setState(() => _month = month.next),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Text(
              s.monthsSettled(fmt.digits('${reg.settledStreak}')),
              key: const Key('streak'),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Text(
              s.hisaabHint,
              style: const TextStyle(color: GrPalette.pencilGrey),
            ),
          ),
          for (final v in reg.vendors)
            if (!month.last.isBefore(v.start))
              Card(
                child: ListTile(
                  key: Key('hisaab-vendor-${v.id}'),
                  title: Text(v.name),
                  subtitle: Text(
                    '${s.registerTotal}: '
                    '${fmt.rupees(reg.bill(v, month).total)}',
                  ),
                  trailing: reg.settlement(v.id, month) != null
                      ? Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.check_circle,
                              color: GrPalette.tickGreen,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              s.settled,
                              style: const TextStyle(
                                color: GrPalette.tickGreenText,
                              ),
                            ),
                          ],
                        )
                      : const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) =>
                          HisaabCheckScreen(vendorId: v.id, month: month),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

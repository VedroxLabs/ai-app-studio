import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../theme/gr_palette.dart';
import '../ads/anchored_banner.dart';
import '../month/month_screen.dart';
import '../onboarding/add_vendors_screen.dart';
import '../register/day.dart';
import '../register/models.dart';
import '../register/register_controller.dart';
import 'away_sheet.dart';

/// Screen 3, home (uniqueness U1): one row per vendor, already filled with
/// the usual entry, so a normal day needs no tap at all. Exceptions are one
/// tap and undoable. The 7-day strip edits recent days.
class AajScreen extends StatefulWidget {
  const AajScreen({super.key});

  @override
  State<AajScreen> createState() => _AajScreenState();
}

class _AajScreenState extends State<AajScreen> {
  /// 0 = today, 1 = yesterday ... 6.
  int _back = 0;

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final reg = deps.register;
    final s = context.s;
    final fmt = context.fmt;
    final day = reg.today.add(-_back);
    final vendors = [
      for (final v in reg.vendors)
        if (reg.counts(v, day)) v,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(s.aajTitle)),
      // The strip and date row scroll with the rows, so nothing fixed can
      // overflow at large text sizes (QA D3). Only the banner stays anchored.
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              key: const Key('aaj-list'),
              padding: const EdgeInsets.only(bottom: 8),
              itemCount: 2 + (vendors.isEmpty ? 1 : vendors.length),
              itemBuilder: (context, i) {
                if (i == 0) {
                  return SizedBox(
                    height: 76,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      itemCount: 7,
                      separatorBuilder: (_, _) => const SizedBox(width: 6),
                      itemBuilder: (context, i) {
                        final d = reg.today.add(-i);
                        final selected = i == _back;
                        return Semantics(
                          selected: selected,
                          button: true,
                          child: InkWell(
                            key: Key('strip-$i'),
                            borderRadius: BorderRadius.circular(12),
                            onTap: () => setState(() => _back = i),
                            child: Container(
                              width: 60,
                              decoration: BoxDecoration(
                                color: selected
                                    ? GrPalette.inkBlue
                                    : GrPalette.paper,
                                border: Border.all(color: GrPalette.ruleLine),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: FittedBox(
                                fit: BoxFit.scaleDown,
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: Column(
                                    children: [
                                      Text(
                                        i == 0 ? s.today : fmt.weekday(d),
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: selected
                                              ? GrPalette.onInk
                                              : GrPalette.pencilGrey,
                                        ),
                                      ),
                                      Text(
                                        fmt.digits('${d.day}'),
                                        style: TextStyle(
                                          fontSize: 20,
                                          fontWeight: FontWeight.w700,
                                          color: selected
                                              ? GrPalette.onInk
                                              : GrPalette.inkBlue,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }
                if (i == 1) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    // Wraps at large text sizes (QA D3).
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 8,
                      children: [
                        Text(
                          fmt.dayMonth(day),
                          key: const Key('aaj-date'),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        TextButton.icon(
                          key: const Key('away'),
                          onPressed: reg.vendors.isEmpty
                              ? null
                              : () => showAwaySheet(context),
                          icon: const Icon(Icons.luggage_outlined),
                          label: Text(s.away),
                        ),
                      ],
                    ),
                  );
                }
                if (vendors.isEmpty) {
                  return Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(s.noVendors, textAlign: TextAlign.center),
                          const SizedBox(height: 12),
                          FilledButton(
                            onPressed: () => Navigator.of(context).push(
                              MaterialPageRoute<void>(
                                builder: (_) => const AddVendorsScreen(),
                              ),
                            ),
                            child: Text(s.addVendor),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                return VendorDayRow(vendor: vendors[i - 2], day: day);
              },
            ),
          ),
          AnchoredBanner(services: deps.services),
        ],
      ),
    );
  }
}

/// Shows "Done · Undo" after an exception.
void showUndo(BuildContext context, RegisterController reg, EntryUndo undo) {
  final s = context.s;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(s.saved),
        duration: const Duration(seconds: 4),
        // Leave on its own: an action snackbar would otherwise stay until
        // dismissed and cover the bottom of the screen.
        persist: false,
        action: SnackBarAction(label: s.undo, onPressed: () => reg.undo(undo)),
      ),
    );
}

/// One vendor on one day.
class VendorDayRow extends StatelessWidget {
  const VendorDayRow({super.key, required this.vendor, required this.day});

  final Vendor vendor;
  final Day day;

  @override
  Widget build(BuildContext context) {
    final reg = AppScope.of(context).register;
    final s = context.s;
    final fmt = context.fmt;
    final v = vendor;
    final entry = reg.entryOn(v.id, day);
    final mark = entry?.mark;
    final presence = v.shape == ServiceShape.presence;
    final qty = reg.qtyOn(v, day);
    final glyph = reg.preset(v.presetKey)?.glyph ?? 'assets/glyphs/other.png';

    final String value;
    final String status;
    switch (mark) {
      case null:
        value = presence ? s.came : '${fmt.qty(qty)} ${v.unit}'.trim();
        status = s.asUsual;
      case DayMark.changed:
        value = '${fmt.qty(qty)} ${v.unit}'.trim();
        status = s.changed;
      case DayMark.absent:
        value = s.didntCome;
        status = '';
      case DayMark.leave:
        value = s.leave;
        status = '';
    }

    Future<void> act(Future<EntryUndo> Function() f) async {
      final u = await f();
      if (context.mounted) showUndo(context, reg, u);
    }

    Widget toggle(String key, String label, DayMark m) {
      final on = mark == m;
      final style = on
          ? FilledButton.styleFrom(
              backgroundColor: GrPalette.inkBlue,
              foregroundColor: GrPalette.onInk,
            )
          : null;
      void onPressed() => act(() => reg.toggleMark(v, day, m));
      return on
          ? FilledButton(
              key: Key('$key-${v.id}'),
              style: style,
              onPressed: onPressed,
              child: Text(label),
            )
          : OutlinedButton(
              key: Key('$key-${v.id}'),
              onPressed: onPressed,
              child: Text(label),
            );
    }

    return Card(
      key: Key('row-${v.id}'),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            InkWell(
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) =>
                      MonthScreen(vendorId: v.id, month: Month.of(day)),
                ),
              ),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 48),
                child: Row(
                  children: [
                    Image.asset(
                      glyph,
                      width: 32,
                      height: 32,
                      color: GrPalette.inkBlue,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            v.name,
                            style: Theme.of(context).textTheme.titleMedium,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          if (status.isNotEmpty)
                            Row(
                              children: [
                                if (mark == null)
                                  const Icon(
                                    Icons.check,
                                    size: 18,
                                    color: GrPalette.tickGreen,
                                  ),
                                Flexible(
                                  child: Text(
                                    status,
                                    style: const TextStyle(
                                      fontSize: 16,
                                      color: GrPalette.pencilGrey,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        value,
                        key: Key('value-${v.id}'),
                        textAlign: TextAlign.right,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (!presence) ...[
                  IconButton.outlined(
                    key: Key('minus-${v.id}'),
                    tooltip: s.less,
                    onPressed: qty <= 0
                        ? null
                        : () => act(
                            () => reg.setQty(v, day, qty - reg.stepFor(v)),
                          ),
                    icon: const Icon(Icons.remove),
                  ),
                  IconButton.outlined(
                    key: Key('plus-${v.id}'),
                    tooltip: s.more,
                    onPressed: () =>
                        act(() => reg.setQty(v, day, qty + reg.stepFor(v))),
                    icon: const Icon(Icons.add),
                  ),
                ],
                toggle('absent', s.didntCome, DayMark.absent),
                toggle('leave', s.leave, DayMark.leave),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

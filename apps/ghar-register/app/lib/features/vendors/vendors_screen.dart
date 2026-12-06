import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/strings.dart';
import '../../theme/gr_palette.dart';
import '../ads/anchored_banner.dart';
import '../month/month_screen.dart';
import '../onboarding/add_vendors_screen.dart';
import '../register/day.dart';
import '../register/models.dart';
import 'vendor_form_screen.dart';

/// Screen 5: vendor list with edit, "rate from date", month view and delete.
class VendorsScreen extends StatelessWidget {
  const VendorsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final reg = deps.register;
    final s = context.s;
    final vendors = reg.vendors;
    return Scaffold(
      appBar: AppBar(title: Text(s.tabVendors)),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              key: const Key('vendors-list'),
              padding: const EdgeInsets.only(bottom: 8),
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: OutlinedButton.icon(
                    key: const Key('add-vendor'),
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (_) => const AddVendorsScreen(),
                      ),
                    ),
                    icon: const Icon(Icons.add),
                    label: Text(s.addVendor),
                  ),
                ),
                for (final v in vendors) _VendorTile(vendor: v),
              ],
            ),
          ),
          AnchoredBanner(services: deps.services),
        ],
      ),
    );
  }
}

class _VendorTile extends StatelessWidget {
  const _VendorTile({required this.vendor});

  final Vendor vendor;

  @override
  Widget build(BuildContext context) {
    final reg = AppScope.of(context).register;
    final s = context.s;
    final fmt = context.fmt;
    final v = vendor;
    final rate = reg.currentRate(v.id);
    final subtitle = v.shape == ServiceShape.presence
        ? '${fmt.rate(rate)} / ${s.perMonth}'
              '${v.freeLeaves > 0 ? ' · ${s.freeLeavesShort(fmt.digits('${v.freeLeaves}'))}' : ''}'
        : '${fmt.qty(v.usual)} ${v.unit} · ${fmt.rate(rate)} / ${v.unit}';
    return Card(
      child: ListTile(
        key: Key('vendor-${v.id}'),
        leading: Image.asset(
          reg.preset(v.presetKey)?.glyph ?? 'assets/glyphs/other.png',
          width: 32,
          height: 32,
          color: GrPalette.inkBlue,
        ),
        title: Text(v.name),
        subtitle: Text(subtitle),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(builder: (_) => VendorFormScreen(vendor: v)),
        ),
        trailing: PopupMenuButton<String>(
          key: Key('vendor-menu-${v.id}'),
          onSelected: (action) async {
            switch (action) {
              case 'edit':
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => VendorFormScreen(vendor: v),
                  ),
                );
              case 'rate':
                await showRateDialog(context, v);
              case 'month':
                await Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        MonthScreen(vendorId: v.id, month: Month.of(reg.today)),
                  ),
                );
              case 'delete':
                await confirmDeleteVendor(context, v);
            }
          },
          itemBuilder: (_) => [
            PopupMenuItem(value: 'edit', child: Text(s.edit)),
            PopupMenuItem(
              key: const Key('menu-rate'),
              value: 'rate',
              child: Text(s.rateFromDate),
            ),
            PopupMenuItem(value: 'month', child: Text(s.monthView)),
            PopupMenuItem(
              key: const Key('menu-delete'),
              value: 'delete',
              child: Text(s.deleteVendor),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> confirmDeleteVendor(BuildContext context, Vendor v) async {
  final s = context.s;
  final reg = AppScope.read(context).register;
  final ok = await showDialog<bool>(
    context: context,
    builder: (c) => AlertDialog(
      title: Text(s.deleteVendorTitle(v.name)),
      content: Text(s.deleteVendorBody),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: Text(s.cancel),
        ),
        TextButton(
          key: const Key('confirm-delete'),
          onPressed: () => Navigator.pop(c, true),
          child: Text(s.delete),
        ),
      ],
    ),
  );
  if (ok ?? false) await reg.deleteVendor(v.id);
}

/// "Rate from date": a new rate that applies from the chosen day on, so the
/// month bill splits by period.
Future<void> showRateDialog(BuildContext context, Vendor v) async {
  final reg = AppScope.read(context).register;
  final s = context.s;
  final fmt = context.fmt;
  final ctrl = TextEditingController(
    text: const Fmt(
      hindi: false,
      hindiDigits: false,
    ).qty(reg.currentRate(v.id)),
  );
  var from = reg.today;
  final result = await showDialog<(double, Day)>(
    context: context,
    builder: (c) => StatefulBuilder(
      builder: (c, setState) => AlertDialog(
        title: Text(s.rateFromDate),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                key: const Key('rate-field'),
                controller: ctrl,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[0-9.]')),
                ],
                decoration: InputDecoration(
                  labelText: v.shape == ServiceShape.presence
                      ? s.fieldRateMonthly
                      : s.fieldRateUnit,
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                key: const Key('rate-date'),
                icon: const Icon(Icons.event),
                label: Text('${s.from}: ${fmt.dayMonth(from)}'),
                onPressed: () async {
                  final t = reg.today;
                  final picked = await showDatePicker(
                    context: c,
                    initialDate: DateTime(from.year, from.month, from.day),
                    firstDate: DateTime(v.start.year, v.start.month),
                    lastDate: DateTime(t.year + 1, t.month, t.day),
                  );
                  if (picked != null) {
                    setState(() => from = Day.fromDateTime(picked));
                  }
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(s.cancel)),
          TextButton(
            key: const Key('rate-save'),
            onPressed: () {
              final r = double.tryParse(ctrl.text.trim());
              if (r != null) Navigator.pop(c, (r, from));
            },
            child: Text(s.save),
          ),
        ],
      ),
    ),
  );
  if (result != null) await reg.addRateChange(v.id, result.$2, result.$1);
}

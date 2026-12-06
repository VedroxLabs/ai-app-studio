import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../platform/file_share.dart';
import '../register/day.dart';
import '../register/models.dart';
import '../register/register_controller.dart';
import 'hisaab_card.dart';

/// Screen 8: the settled month as a card. Share goes through the system
/// chooser (GR-7); "Paid ✓" is the user's own label (GR-2). "Done" closes;
/// there is no interstitial anywhere in v1 (GR-5).
class HisaabCardScreen extends StatefulWidget {
  const HisaabCardScreen({
    super.key,
    required this.vendorId,
    required this.month,
  });

  final int vendorId;
  final Month month;

  @override
  State<HisaabCardScreen> createState() => _HisaabCardScreenState();
}

class _HisaabCardScreenState extends State<HisaabCardScreen> {
  bool _sharing = false;

  Future<void> _share(HisaabCardData data) async {
    if (_sharing) return;
    setState(() => _sharing = true);
    final deps = AppScope.read(context);
    final failed = context.s.shareFailed;
    try {
      final png = await renderPng(
        HisaabCardPainter(data),
        HisaabCardPainter.canvasSize,
      );
      await shareBytes(
        sharer: deps.sharer,
        cacheDir: deps.cacheDir,
        bytes: png,
        fileName:
            'hisaab-${widget.month.year}-${widget.month.month}-${widget.vendorId}.png',
        mimeType: 'image/png',
      );
      deps.services.analytics.logEvent('card_shared');
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(failed)));
      }
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reg = AppScope.of(context).register;
    final s = context.s;
    final v = reg.vendor(widget.vendorId);
    final settlement = reg.settlement(widget.vendorId, widget.month);
    if (v == null || settlement == null) return Scaffold(appBar: AppBar());
    final data = cardData(context, reg, v, widget.month, settlement);
    return Scaffold(
      appBar: AppBar(title: Text(s.cardTitle)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            HisaabCard(key: const Key('hisaab-card'), data: data),
            const SizedBox(height: 8),
            SwitchListTile(
              key: const Key('paid-toggle'),
              contentPadding: EdgeInsets.zero,
              title: Text(s.paidLabel),
              subtitle: Text(s.paidLabelHint),
              value: settlement.paid,
              onChanged: (p) => reg.setPaid(v.id, widget.month, p),
            ),
            const SizedBox(height: 8),
            FilledButton.icon(
              key: const Key('share-card'),
              onPressed: _sharing ? null : () => _share(data),
              icon: const Icon(Icons.share),
              label: Text(s.share),
            ),
            const SizedBox(height: 12),
            OutlinedButton(
              key: const Key('card-done'),
              onPressed: () => Navigator.of(context).pop(),
              child: Text(s.done),
            ),
          ],
        ),
      ),
    );
  }
}

/// Builds the card contents for [v] in [month].
HisaabCardData cardData(
  BuildContext context,
  RegisterController reg,
  Vendor v,
  Month month,
  Settlement settlement,
) {
  final fmt = context.fmt;
  final bill = reg.bill(v, month);
  final rate = reg.rateOn(v.id, month.last);
  final household = reg.settings.householdName.trim();
  final usual = v.shape == ServiceShape.presence
      ? '${fmt.rate(rate)} / महीना · month'
      : '${fmt.qty(v.usual)} ${v.unit} रोज़ · daily · ${fmt.rate(rate)} / ${v.unit}';
  return HisaabCardData(
    bill: bill,
    title: vendorTitleBoth(reg, v),
    subtitle: [if (household.isNotEmpty) household, usual].join('  ·  '),
    asked: settlement.asked,
    paid: settlement.paid,
    fmt: fmt,
  );
}

/// "दूध · Doodh" when the vendor still has its preset name, else its name.
String vendorTitleBoth(RegisterController reg, Vendor v) {
  final p = reg.preset(v.presetKey);
  if (p == null || p.key == 'other') return v.name;
  final en = p.en.split(' (').first;
  if (v.name != p.hi && v.name != p.en && v.name != en) return v.name;
  return '${p.hi} · $en';
}

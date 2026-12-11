import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_config.dart';
import '../../app/app_scope.dart';
import '../../app/strings.dart';
import '../../theme/gr_palette.dart';
import '../export/year_pdf.dart';
import '../hisaab/hisaab_card_screen.dart';
import '../ads/rewarded_offer.dart';
import '../platform/file_share.dart';
import '../register/day.dart';
import '../vendors/vendors_screen.dart';

/// Screen 9. No ads on this screen; the only ad is the opt-in rewarded ad
/// behind "make the year PDF" (GR-6).
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _busy = false;

  void _snack(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  // Reminder (GR-9) ----------------------------------------------------------

  Future<void> _toggleReminder(bool on) async {
    final deps = AppScope.read(context);
    final reg = deps.register;
    final s = context.s;
    if (!on) {
      await deps.reminders.cancel();
      await reg.updateSettings(reg.settings.copyWith(reminderOn: false));
      return;
    }
    // In-context explanation in Hindi and English, before the system asks.
    final go = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        key: const Key('reminder-explain'),
        title: Text(s.reminderExplainTitle),
        content: const SingleChildScrollView(
          child: Text(
            'हर दिन एक बार "आज का रजिस्टर" याद दिलाएँगे। इसमें किसी का नाम '
            'या रकम नहीं होगी। इसके लिए Android सूचना की अनुमति माँगेगा।\n\n'
            'Once a day we remind you: "Aaj ka register". It never shows a '
            'name or an amount. Android will ask to allow notifications.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(s.cancel),
          ),
          TextButton(
            key: const Key('reminder-continue'),
            onPressed: () => Navigator.pop(c, true),
            child: Text(s.continueLabel),
          ),
        ],
      ),
    );
    if (go != true) return;
    final granted = await deps.reminders.requestPermission();
    if (!granted) {
      if (mounted) _snack(s.reminderDenied);
      return;
    }
    final m = reg.settings.reminderMinutes;
    await deps.reminders.scheduleDaily(hour: m ~/ 60, minute: m % 60);
    await reg.updateSettings(reg.settings.copyWith(reminderOn: true));
  }

  Future<void> _pickTime() async {
    final deps = AppScope.read(context);
    final reg = deps.register;
    final m = reg.settings.reminderMinutes;
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: m ~/ 60, minute: m % 60),
    );
    if (t == null) return;
    await reg.updateSettings(
      reg.settings.copyWith(reminderMinutes: t.hour * 60 + t.minute),
    );
    if (reg.settings.reminderOn) {
      await deps.reminders.scheduleDaily(hour: t.hour, minute: t.minute);
    }
  }

  // Household name -------------------------------------------------------------

  Future<void> _editHousehold() async {
    final reg = AppScope.read(context).register;
    final s = context.s;
    final ctrl = TextEditingController(text: reg.settings.householdName);
    final name = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(s.householdName),
        content: TextField(
          key: const Key('household-field'),
          controller: ctrl,
          maxLength: 30,
          decoration: InputDecoration(helperText: s.householdHelper),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(s.cancel)),
          TextButton(
            key: const Key('household-save'),
            onPressed: () => Navigator.pop(c, ctrl.text.trim()),
            child: Text(s.save),
          ),
        ],
      ),
    );
    if (name != null) {
      await reg.updateSettings(reg.settings.copyWith(householdName: name));
    }
  }

  // Year PDF (GR-6) ---------------------------------------------------------

  bool _adFree(StudioServices services) =>
      services.session.isFirstSession || !services.ads.isReady;

  /// Set while an opt-in rewarded ad loads; cancelled if Settings goes
  /// away (QA D2), so a late ad is discarded and never shows over Aaj.
  AdsService? _pendingAds;

  @override
  void dispose() {
    _pendingAds?.cancelRewarded();
    super.dispose();
  }

  void _cancelAd() => _pendingAds?.cancelRewarded();

  Future<void> _yearPdf() async {
    if (_busy) return;
    final deps = AppScope.read(context);
    final s = context.s;
    final fmt = context.fmt;
    final messenger = ScaffoldMessenger.of(context);
    final reg = deps.register;
    final year = reg.today.year;
    if (reg.vendors.isEmpty) {
      _snack(s.noVendors);
      return;
    }
    // No ad of any kind in the first session, and none when consent does
    // not allow ads: the PDF is made straight away.
    if (!_adFree(deps.services)) {
      // Offer first (GR-6): nothing loads unless the user taps Watch ad.
      final watch = await showRewardedOffer(
        context,
        title: s.offerTitle,
        body: s.offerBody(fmt.digits('$year')),
      );
      if (!watch || !mounted) return;
      final ads = deps.services.ads;
      while (true) {
        setState(() => _pendingAds = ads);
        // Always grants: rewarded or closed early, the PDF is made.
        final result = await ads.showRewarded(onReward: () {});
        if (mounted) setState(() => _pendingAds = null);
        if (result == RewardedResult.cancelled) return;
        if (result.wasShown) break;
        if (!mounted) return;
        final choice = await showDialog<String>(
          context: context,
          builder: (c) => AlertDialog(
            key: const Key('ad-failed'),
            title: Text(s.adFailedTitle),
            content: Text(s.adFailedBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c, 'cancel'),
                child: Text(s.cancel),
              ),
              TextButton(
                key: const Key('ad-make-anyway'),
                onPressed: () => Navigator.pop(c, 'make'),
                child: Text(s.makeWithoutAd),
              ),
              TextButton(
                key: const Key('ad-retry'),
                onPressed: () => Navigator.pop(c, 'retry'),
                child: Text(s.retry),
              ),
            ],
          ),
        );
        if (choice == 'retry' && mounted) continue;
        if (choice == 'make') break;
        return;
      }
    }
    // Once an ad was shown the PDF is made even if Settings is gone: the
    // work below uses only captured services, never this State.
    if (mounted) setState(() => _busy = true);
    try {
      final household = reg.settings.householdName.trim();
      final pages = YearPageData.fromRegister(
        reg,
        year,
        title: (v) => vendorTitleBoth(reg, v),
        subtitle: [
          if (household.isNotEmpty) household,
          'वार्षिक रजिस्टर · year register',
        ].join(' · '),
      );
      final bytes = await deps.yearPdf.make(pages, fmt);
      await shareBytes(
        sharer: deps.sharer,
        cacheDir: deps.cacheDir,
        bytes: bytes,
        fileName: 'ghar-register-$year.pdf',
        mimeType: 'application/pdf',
      );
      deps.services.analytics.logEvent('year_pdf');
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text(s.shareFailed)));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  // Deletion -----------------------------------------------------------------

  Future<void> _deleteVendor() async {
    final reg = AppScope.read(context).register;
    final s = context.s;
    final v = await showDialog<int>(
      context: context,
      builder: (c) => SimpleDialog(
        title: Text(s.deleteVendor),
        children: [
          for (final x in reg.vendors)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(c, x.id),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(x.name),
              ),
            ),
        ],
      ),
    );
    final vendor = v == null ? null : reg.vendor(v);
    if (vendor != null && mounted) await confirmDeleteVendor(context, vendor);
  }

  Future<void> _deleteMonth() async {
    final reg = AppScope.read(context).register;
    final s = context.s;
    final fmt = context.fmt;
    var month = Month.of(reg.today);
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setState) => AlertDialog(
          title: Text(s.deleteMonth),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  IconButton(
                    tooltip: s.previousMonth,
                    onPressed: () => setState(() => month = month.previous),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Text(fmt.month(month), textAlign: TextAlign.center),
                  ),
                  IconButton(
                    tooltip: s.nextMonth,
                    onPressed: () => setState(() => month = month.next),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
              Text(s.deleteMonthBody),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: Text(s.cancel),
            ),
            TextButton(
              key: const Key('confirm-delete-month'),
              onPressed: () => Navigator.pop(c, true),
              child: Text(s.delete),
            ),
          ],
        ),
      ),
    );
    if (ok ?? false) await reg.deleteMonth(month);
  }

  Future<void> _deleteAll() async {
    final reg = AppScope.read(context).register;
    final s = context.s;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(s.deleteAll),
        content: Text(s.deleteAllBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(s.cancel),
          ),
          TextButton(
            key: const Key('confirm-delete-all'),
            onPressed: () => Navigator.pop(c, true),
            child: Text(s.delete),
          ),
        ],
      ),
    );
    if (ok ?? false) await reg.deleteAll();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Scaffold(
      appBar: AppBar(title: Text(s.tabSettings)),
      body: PopScope(
        canPop: _pendingAds == null,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _cancelAd();
        },
        child: Stack(
          children: [
            _list(context),
            if (_pendingAds != null) AdLoadingOverlay(onCancel: _cancelAd),
          ],
        ),
      ),
    );
  }

  Widget _list(BuildContext context) {
    final deps = AppScope.of(context);
    final reg = deps.register;
    final settings = reg.settings;
    final s = context.s;
    final fmt = context.fmt;
    final adFree = _adFree(deps.services);
    return ListView(
      key: const Key('settings-list'),
      children: [
        ListTile(title: Text(s.language)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                key: const Key('settings-lang-hi'),
                label: const Text(FixedText.hindi),
                selected: settings.language == 'hi',
                onSelected: (_) =>
                    reg.updateSettings(settings.copyWith(language: 'hi')),
              ),
              ChoiceChip(
                key: const Key('settings-lang-en'),
                label: const Text(FixedText.english),
                selected: settings.language == 'en',
                onSelected: (_) =>
                    reg.updateSettings(settings.copyWith(language: 'en')),
              ),
            ],
          ),
        ),
        SwitchListTile(
          key: const Key('hindi-numerals'),
          title: Text(s.hindiNumerals),
          subtitle: Text(s.hindiNumeralsHint),
          value: settings.hindiNumerals,
          onChanged: (v) =>
              reg.updateSettings(settings.copyWith(hindiNumerals: v)),
        ),
        const Divider(),
        SwitchListTile(
          key: const Key('reminder-toggle'),
          title: Text(s.reminder),
          subtitle: Text(s.reminderHint),
          value: settings.reminderOn,
          onChanged: _toggleReminder,
        ),
        ListTile(
          key: const Key('reminder-time'),
          enabled: settings.reminderOn,
          leading: const Icon(Icons.schedule),
          title: Text(s.reminderTime),
          trailing: Text(fmt.time(settings.reminderMinutes)),
          onTap: _pickTime,
        ),
        const Divider(),
        ListTile(
          key: const Key('household'),
          leading: const Icon(Icons.home_outlined),
          title: Text(s.householdName),
          subtitle: Text(
            settings.householdName.isEmpty
                ? s.householdHelper
                : settings.householdName,
          ),
          onTap: _editHousehold,
        ),
        ListTile(
          key: const Key('year-pdf'),
          leading: _busy
              ? const SizedBox.square(
                  dimension: 24,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.picture_as_pdf_outlined),
          title: Text(adFree ? s.yearPdf : s.yearPdfWithAd),
          subtitle: Text(s.yearPdfHint(fmt.digits('${reg.today.year}'))),
          onTap: _busy ? null : _yearPdf,
        ),
        const Divider(),
        ListTile(
          key: const Key('delete-vendor'),
          leading: const Icon(Icons.person_remove_outlined),
          title: Text(s.deleteVendor),
          enabled: reg.vendors.isNotEmpty,
          onTap: _deleteVendor,
        ),
        ListTile(
          key: const Key('delete-month'),
          leading: const Icon(Icons.event_busy_outlined),
          title: Text(s.deleteMonth),
          onTap: _deleteMonth,
        ),
        ListTile(
          key: const Key('delete-all'),
          leading: const Icon(Icons.delete_forever_outlined),
          title: Text(s.deleteAll),
          onTap: _deleteAll,
        ),
        const Divider(),
        Padding(
          padding: const EdgeInsets.all(16),
          child: Text(
            s.privacyLine,
            key: const Key('privacy-line'),
            style: const TextStyle(color: GrPalette.pencilGrey),
          ),
        ),
        StudioSettingsTiles(
          services: deps.services,
          appName: AppConfig.appName,
          labels: StudioSettingsLabels.forLanguageCode(
            Localizations.localeOf(context).languageCode,
          ),
        ),
        ListTile(
          key: const Key('credits'),
          leading: const Icon(Icons.info_outline),
          title: Text(s.credits),
          onTap: () => showDialog<void>(
            context: context,
            builder: (c) => AlertDialog(
              title: Text(s.credits),
              content: SingleChildScrollView(child: Text(s.creditsBody)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(c),
                  child: Text(s.done),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 24),
      ],
    );
  }
}

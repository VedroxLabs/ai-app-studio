import 'package:flutter/services.dart';

import 'package:material_ui/material_ui.dart';
import 'package:studio_base/studio_base.dart';

import '../../app/app_config.dart';
import '../../app/scope.dart';
import '../../app/strings.dart';
import '../../theme/hf_palette.dart';
import '../backup/backup_crypto.dart';
import '../common/widgets.dart';
import '../data/folio_controller.dart';

/// Screen 10: theme, paper, encrypted backup and restore, delete all, and
/// the studio compliance tiles (privacy policy, licences). No privacy
/// options tile: there is no ads SDK and no consent form.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.services, this.iterations});

  final StudioBaseServices services;

  /// Key-derivation iterations (tests use fewer; production 600,000).
  final int? iterations;

  Future<void> _backup(BuildContext context, FolioController c) async {
    final pass = await showDialog<String>(
      context: context,
      builder: (_) => const _PassphraseDialog(confirm: true),
    );
    if (pass == null || !context.mounted) return;
    final files = FolioScope.filesOf(context);
    bool ok;
    try {
      final bytes = await withProgress<Uint8List>(
        context,
        Strings.encrypting,
        (progress) => encryptBackup(
          c.backupPayload(),
          pass,
          iterations: iterations ?? backupIterations,
          onProgress: (p) => progress.value = p,
        ),
      );
      if (!context.mounted) return;
      ok = await files.saveDocument(
        Strings.backupFileName,
        backupMimeType,
        bytes,
      );
    } on Object {
      // Platform channel errors (busy, io) or an encryption failure.
      ok = false;
    }
    if (context.mounted) {
      showMessage(context, ok ? Strings.backupSaved : Strings.notSaved);
    }
  }

  Future<void> _restore(BuildContext context, FolioController c) async {
    final files = FolioScope.filesOf(context);
    Uint8List? file;
    try {
      file = await files.openDocument();
    } on PlatformException catch (e) {
      if (context.mounted) {
        showMessage(
          context,
          e.code == 'tooLarge' ? Strings.notABackup : Strings.couldNotOpen,
        );
      }
      return;
    } on Object {
      if (context.mounted) showMessage(context, Strings.couldNotOpen);
      return;
    }
    if (file == null || !context.mounted) return;
    final picked = file;
    final pass = await showDialog<String>(
      context: context,
      builder: (_) => const _PassphraseDialog(confirm: false),
    );
    if (pass == null || !context.mounted) return;
    Uint8List payload;
    try {
      payload = await withProgress<Uint8List>(
        context,
        Strings.decrypting,
        (progress) =>
            decryptBackup(picked, pass, onProgress: (p) => progress.value = p),
      );
    } on BackupException catch (e) {
      if (context.mounted) {
        showMessage(
          context,
          e.reason == 'wrongPassphrase'
              ? Strings.wrongPassphrase
              : Strings.notABackup,
        );
      }
      return;
    } on Object {
      if (context.mounted) showMessage(context, Strings.notABackup);
      return;
    }
    if (!context.mounted) return;
    final ok = await confirm(
      context,
      message: Strings.restoreConfirm,
      action: Strings.restore,
    );
    if (!ok) return;
    try {
      await c.restorePayload(payload);
    } on Object {
      if (context.mounted) showMessage(context, Strings.notABackup);
      return;
    }
    if (context.mounted) showMessage(context, Strings.restored);
  }

  Future<void> _deleteAll(BuildContext context, FolioController c) async {
    final ok = await confirm(
      context,
      message: Strings.deleteAllConfirm,
      action: Strings.delete,
    );
    if (!ok || !context.mounted) return;
    Navigator.of(context).popUntil((r) => r.isFirst);
    await c.deleteAll();
  }

  @override
  Widget build(BuildContext context) {
    final c = FolioScope.of(context);
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.settingsTitle)),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: HfSpace.s),
        children: [
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: HfSpace.m),
            child: SectionLabel(Strings.themeLabel),
          ),
          RadioGroup<String>(
            groupValue: c.themeMode,
            onChanged: (v) => c.setTheme(v ?? 'system'),
            child: const Column(
              children: [
                RadioListTile(
                  value: 'system',
                  title: Text(Strings.themeSystem),
                ),
                RadioListTile(value: 'light', title: Text(Strings.themeLight)),
                RadioListTile(value: 'dark', title: Text(Strings.themeDark)),
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: HfSpace.m),
            child: SectionLabel(Strings.paperDefaultLabel),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: HfSpace.m),
            child: SegmentedButton<PaperSize>(
              showSelectedIcon: false,
              segments: [
                for (final p in PaperSize.values)
                  ButtonSegment(
                    value: p,
                    label: Text(Strings.paperName(p.name)),
                  ),
              ],
              selected: {c.paper},
              onSelectionChanged: (s) => c.setPaper(s.first),
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: HfSpace.m),
            child: SectionLabel(Strings.backupSection),
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text(Strings.makeBackup),
            subtitle: const Text(Strings.makeBackupSub),
            onTap: () => _backup(context, c),
          ),
          ListTile(
            leading: const Icon(Icons.settings_backup_restore),
            title: const Text(Strings.restoreBackup),
            subtitle: const Text(Strings.restoreBackupSub),
            onTap: () => _restore(context, c),
          ),
          ListTile(
            leading: const Icon(Icons.delete_forever_outlined),
            title: const Text(Strings.deleteAll),
            subtitle: const Text(Strings.deleteAllSub),
            onTap: () => _deleteAll(context, c),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: HfSpace.m),
            child: SectionLabel(Strings.privacySection),
          ),
          StudioBaseSettingsTiles(
            services: services,
            appName: AppConfig.appName,
            appVersion: AppConfig.appVersion,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: HfSpace.m),
            child: SectionLabel(Strings.creditsLabel),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: HfSpace.m),
            child: Text(Strings.credits, style: text.bodyMedium),
          ),
          const SizedBox(height: HfSpace.xl),
        ],
      ),
    );
  }
}

class _PassphraseDialog extends StatefulWidget {
  const _PassphraseDialog({required this.confirm});

  final bool confirm;

  @override
  State<_PassphraseDialog> createState() => _PassphraseDialogState();
}

class _PassphraseDialogState extends State<_PassphraseDialog> {
  final _a = TextEditingController();
  final _b = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _a.dispose();
    _b.dispose();
    super.dispose();
  }

  void _submit() {
    if (widget.confirm) {
      if (_a.text.length < 8) {
        setState(() => _error = Strings.passphraseShort);
        return;
      }
      if (_a.text != _b.text) {
        setState(() => _error = Strings.passphraseMismatch);
        return;
      }
    }
    if (_a.text.isEmpty) return;
    Navigator.pop(context, _a.text);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.confirm ? Strings.makeBackup : Strings.restoreBackup),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (widget.confirm) ...[
              const Text(Strings.lostPassphraseWarning),
              const SizedBox(height: HfSpace.m),
            ],
            TextField(
              controller: _a,
              obscureText: true,
              autocorrect: false,
              enableSuggestions: false,
              decoration: const InputDecoration(
                labelText: Strings.passphraseLabel,
              ),
            ),
            if (widget.confirm) ...[
              const SizedBox(height: HfSpace.s),
              TextField(
                controller: _b,
                obscureText: true,
                autocorrect: false,
                enableSuggestions: false,
                decoration: const InputDecoration(
                  labelText: Strings.passphraseAgain,
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: HfSpace.s),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text(Strings.cancel),
        ),
        FilledButton(
          onPressed: _submit,
          child: Text(widget.confirm ? Strings.save : Strings.continueLabel),
        ),
      ],
    );
  }
}

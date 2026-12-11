import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/scope.dart';
import '../../app/strings.dart';
import '../../theme/hf_palette.dart';
import '../common/widgets.dart';
import '../data/folio_controller.dart';

/// Screen 1: set the host's mark, then a sample table or a fresh start.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({super.key});

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  final _initials = TextEditingController();
  String _crest = 'ring';
  bool _busy = false;

  @override
  void dispose() {
    _initials.dispose();
    super.dispose();
  }

  String get _clean => FolioController.cleanInitials(_initials.text);

  Future<void> _finish({required bool sample}) async {
    if (_busy) return;
    setState(() => _busy = true);
    final controller = FolioScope.read(context);
    Map<String, dynamic>? json;
    if (sample) {
      json = jsonDecode(
        await rootBundle.loadString('assets/sample/sample_table.json'),
      ) as Map<String, dynamic>;
    }
    HapticFeedback.lightImpact();
    await controller.finishWelcome(
      initials: _clean.isEmpty
          ? ((json?['host'] as Map?)?['initials'] as String? ?? 'H')
          : _clean,
      crest: _crest,
      sample: json,
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(HfSpace.l),
          children: [
            const SizedBox(height: HfSpace.l),
            Text(
              Strings.appName,
              style: text.displaySmall,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: HfSpace.s),
            Text(
              Strings.welcomeTitle,
              style: text.titleLarge?.copyWith(fontStyle: FontStyle.italic),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: HfSpace.l),
            Center(
              child: MonogramView(
                initials: _clean.isEmpty ? 'H' : _clean,
                crest: _crest,
                size: 140,
              ),
            ),
            const SizedBox(height: HfSpace.l),
            Text(Strings.welcomeIntro, style: text.bodyLarge),
            const SizedBox(height: HfSpace.m),
            TextField(
              controller: _initials,
              maxLength: 3,
              textCapitalization: TextCapitalization.characters,
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[A-Za-zÀ-ɏ]')),
              ],
              decoration: const InputDecoration(
                labelText: Strings.initialsLabel,
                helperText: Strings.initialsHelper,
              ),
              onChanged: (_) => setState(() {}),
            ),
            const SectionLabel(Strings.crestStyleLabel),
            CrestPicker(
              initials: _clean,
              selected: _crest,
              onSelected: (s) => setState(() => _crest = s),
            ),
            const SizedBox(height: HfSpace.l),
            Text(
              Strings.privacyLine,
              style: text.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: HfSpace.m),
            FilledButton(
              onPressed: _busy || _clean.isEmpty
                  ? null
                  : () => _finish(sample: false),
              child: const Text(Strings.startFresh),
            ),
            const SizedBox(height: HfSpace.s),
            OutlinedButton(
              onPressed: _busy ? null : () => _finish(sample: true),
              child: const Text(Strings.trySample),
            ),
          ],
        ),
      ),
    );
  }
}

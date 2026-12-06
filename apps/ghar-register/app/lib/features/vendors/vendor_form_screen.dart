import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../register/models.dart';
import '../register/presets.dart';
import '../../app/strings.dart';

/// Add or edit a vendor. Fields are exactly those allowed by compliance
/// GR-3: name, shape, usual quantity, unit, rate, free leave days, a short
/// note. Nothing else (no phone, address, photo or ID).
class VendorFormScreen extends StatefulWidget {
  const VendorFormScreen({super.key, this.preset, this.vendor})
    : assert(preset != null || vendor != null);

  final ServicePreset? preset;
  final Vendor? vendor;

  @override
  State<VendorFormScreen> createState() => _VendorFormScreenState();
}

class _VendorFormScreenState extends State<VendorFormScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _usual;
  late final TextEditingController _unit;
  late final TextEditingController _rate;
  late final TextEditingController _free;
  late final TextEditingController _note;
  late ServiceShape _shape;
  late bool _noDeduction;
  bool _init = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_init) return;
    _init = true;
    final hindi = context.isHindi;
    final reg = AppScope.read(context).register;
    final v = widget.vendor;
    final p = widget.preset ?? reg.preset(v!.presetKey);
    String n(double x) => Fmt(hindi: hindi, hindiDigits: false).qty(x);
    _shape = v?.shape ?? p!.shape;
    _noDeduction = v?.noDeduction ?? false;
    _name = TextEditingController(text: v?.name ?? p!.name(hindi));
    _usual = TextEditingController(text: n(v?.usual ?? p!.usual));
    _unit = TextEditingController(text: v?.unit ?? p!.unit(hindi));
    _rate = TextEditingController(
      text: n(v != null ? reg.currentRate(v.id) : p!.rate),
    );
    _free = TextEditingController(
      text: '${v?.freeLeaves ?? p?.freeLeaves ?? 0}',
    );
    _note = TextEditingController(text: v?.note ?? '');
  }

  @override
  void dispose() {
    for (final c in [_name, _usual, _unit, _rate, _free, _note]) {
      c.dispose();
    }
    super.dispose();
  }

  double? _num(String t) => double.tryParse(t.trim().replaceAll(',', ''));

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    final reg = AppScope.read(context).register;
    final presence = _shape == ServiceShape.presence;
    final usual = presence ? 1.0 : _num(_usual.text)!;
    final rate = _num(_rate.text)!;
    final free = presence ? int.tryParse(_free.text.trim()) ?? 0 : 0;
    final v = widget.vendor;
    if (v == null) {
      await reg.addVendor(
        presetKey: widget.preset!.key,
        name: _name.text,
        shape: _shape,
        usual: usual,
        unit: _unit.text,
        rate: rate,
        freeLeaves: free,
        noDeduction: presence && _noDeduction,
        note: _note.text,
      );
    } else {
      await reg.updateVendor(
        v.copyWith(
          name: _name.text,
          shape: _shape,
          usual: usual,
          unit: _unit.text,
          freeLeaves: free,
          noDeduction: presence && _noDeduction,
          note: _note.text,
        ),
        rate: rate,
      );
    }
    if (mounted) Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final presence = _shape == ServiceShape.presence;
    final numbers = [FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))];
    String? required(String? t) => _num(t ?? '') == null ? s.enterNumber : null;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.vendor == null ? s.newVendor : s.editVendor),
      ),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                key: const Key('field-name'),
                controller: _name,
                maxLength: 30,
                decoration: InputDecoration(labelText: s.fieldName),
                validator: (t) => (t ?? '').trim().isEmpty ? s.enterName : null,
              ),
              const SizedBox(height: 8),
              Text(s.fieldShape),
              const SizedBox(height: 4),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final shape in ServiceShape.values)
                    ChoiceChip(
                      key: Key('shape-${shape.name}'),
                      label: Text(switch (shape) {
                        ServiceShape.quantity => s.shapeQuantity,
                        ServiceShape.count => s.shapeCount,
                        ServiceShape.presence => s.shapePresence,
                      }),
                      selected: _shape == shape,
                      onSelected: (_) => setState(() => _shape = shape),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (!presence) ...[
                TextFormField(
                  key: const Key('field-usual'),
                  controller: _usual,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: numbers,
                  decoration: InputDecoration(labelText: s.fieldUsual),
                  validator: required,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('field-unit'),
                  controller: _unit,
                  maxLength: 12,
                  decoration: InputDecoration(labelText: s.fieldUnit),
                ),
                const SizedBox(height: 8),
              ],
              TextFormField(
                key: const Key('field-rate'),
                controller: _rate,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                inputFormatters: numbers,
                decoration: InputDecoration(
                  labelText: presence ? s.fieldRateMonthly : s.fieldRateUnit,
                ),
                validator: required,
              ),
              if (presence) ...[
                const SizedBox(height: 16),
                TextFormField(
                  key: const Key('field-free'),
                  controller: _free,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: InputDecoration(labelText: s.fieldFreeLeaves),
                ),
                SwitchListTile(
                  key: const Key('field-no-deduction'),
                  contentPadding: EdgeInsets.zero,
                  title: Text(s.fieldNoDeduction),
                  value: _noDeduction,
                  onChanged: (v) => setState(() => _noDeduction = v),
                ),
              ],
              const SizedBox(height: 16),
              TextFormField(
                key: const Key('field-note'),
                controller: _note,
                maxLength: Vendor.maxNote,
                decoration: InputDecoration(
                  labelText: s.fieldNote,
                  helperText: s.fieldNoteHelper,
                  helperMaxLines: 2,
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                key: const Key('vendor-save'),
                onPressed: _save,
                child: Text(s.save),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../models/medicine.dart';
import '../services/med_store.dart';

/// 薬の追加・編集。
class MedicineEditScreen extends StatefulWidget {
  const MedicineEditScreen({super.key, required this.store, this.medicine});

  final MedStore store;
  final Medicine? medicine;

  @override
  State<MedicineEditScreen> createState() => _MedicineEditScreenState();
}

class _MedicineEditScreenState extends State<MedicineEditScreen> {
  final _form = GlobalKey<FormState>();
  late final Medicine? _old = widget.medicine;
  late final _name = TextEditingController(text: _old?.name);
  late final _dose = TextEditingController(text: _old?.doseLabel);
  // 間隔は薬ごとに違うため、もっともらしい初期値は入れず必ず入力してもらう
  late final _hours = TextEditingController(
    text: _old == null ? '' : '${_old.intervalMinutes ~/ 60}',
  );
  late final _minutes = TextEditingController(
    text: '${(_old?.intervalMinutes ?? 0) % 60}',
  );
  late final _max = TextEditingController(
    text: _old?.maxPer24h?.toString() ?? '',
  );

  @override
  void dispose() {
    for (final c in [_name, _dose, _hours, _minutes, _max]) {
      c.dispose();
    }
    super.dispose();
  }

  int _int(TextEditingController c) => int.tryParse(c.text) ?? 0;
  int get _interval => _int(_hours) * 60 + _int(_minutes);

  void _save() {
    if (!_form.currentState!.validate()) return;
    widget.store.saveMedicine(
      Medicine(
        id: _old?.id ?? widget.store.newId(),
        name: _name.text.trim(),
        doseLabel: _dose.text.trim(),
        intervalMinutes: _interval,
        maxPer24h: int.tryParse(_max.text),
      ),
    );
    Navigator.pop(context);
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final count = widget.store.doseTimes(medicineId: _old!.id).length;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.deleteMedicineTitle(_old.name)),
        content: Text(l.deleteMedicineBody(count)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok != true || !mounted) return;
    widget.store.deleteMedicine(_old.id);
    Navigator.pop(context);
  }

  Widget _number(
    TextEditingController controller,
    String label,
    String? Function(String?) validator, {
    int digits = 3,
  }) => TextFormField(
    controller: controller,
    keyboardType: TextInputType.number,
    inputFormatters: [
      FilteringTextInputFormatter.digitsOnly,
      LengthLimitingTextInputFormatter(digits),
    ],
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
    validator: validator,
  );

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    const gap = SizedBox(height: 16);
    return Scaffold(
      appBar: AppBar(
        title: Text(_old == null ? l.addMedicine : l.editMedicine),
        actions: [
          if (_old != null)
            IconButton(
              onPressed: _delete,
              tooltip: l.delete,
              icon: const Icon(Icons.delete_outline),
            ),
        ],
      ),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _name,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l.fieldName,
                border: const OutlineInputBorder(),
              ),
              validator: (v) => v!.trim().isEmpty ? l.errName : null,
            ),
            gap,
            TextFormField(
              controller: _dose,
              textInputAction: TextInputAction.next,
              decoration: InputDecoration(
                labelText: l.fieldDose,
                hintText: l.fieldDoseHint,
                border: const OutlineInputBorder(),
              ),
            ),
            gap,
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  flex: 2,
                  child: _number(
                    _hours,
                    l.fieldIntervalHours,
                    (_) => _interval < 1 ? l.errInterval : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _number(
                    _minutes,
                    l.fieldIntervalMinutes,
                    (_) => _int(_minutes) > 59 ? l.errMinutes : null,
                    digits: 2,
                  ),
                ),
              ],
            ),
            gap,
            _number(
              _max,
              l.fieldMax,
              (v) => v!.isNotEmpty && _int(_max) < 1 ? l.errMax : null,
              digits: 2,
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: Text(l.save)),
            gap,
            Text(l.disclaimer, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

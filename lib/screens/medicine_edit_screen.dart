import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/medicine.dart';
import '../services/med_store.dart';
import '../widgets/medicine_form.dart';

/// 薬の追加・編集。
class MedicineEditScreen extends StatefulWidget {
  const MedicineEditScreen({
    super.key,
    required this.store,
    this.medicine,
    this.track,
  });

  final MedStore store;
  final Medicine? medicine;

  /// 「対象にする」の初期値。null なら [medicine] の今の値。
  final bool? track;

  @override
  State<MedicineEditScreen> createState() => _MedicineEditScreenState();
}

class _MedicineEditScreenState extends State<MedicineEditScreen> {
  final _form = GlobalKey<FormState>();
  late final Medicine? _old = widget.medicine;
  late final _fields = MedicineFormController(
    name: _old?.name ?? '',
    doseLabel: _old?.doseLabel ?? '',
    usage: _old?.usage ?? '',
    hospital: _old?.hospital ?? '',
    intervalMinutes: _old?.intervalMinutes,
    maxPer24h: _old?.maxPer24h,
    tracked: widget.track ?? _old?.tracked ?? true,
  );

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  void _save() {
    if (!_form.currentState!.validate()) return;
    widget.store.saveMedicine(
      _fields.toMedicine(_old?.id ?? widget.store.newId()),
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

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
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
            MedicineFormFields(controller: _fields),
            const SizedBox(height: 24),
            FilledButton(onPressed: _save, child: Text(l.save)),
            const SizedBox(height: 16),
            Text(l.disclaimer, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

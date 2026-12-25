import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/medicine.dart';
import '../services/format.dart';
import '../services/med_store.dart';
import '../services/medicine_import.dart';
import '../widgets/medicine_form.dart';

/// 読み取った薬1件の取り込み方。
class _Draft {
  _Draft(this.imported, this.targetId, this.include)
    : fields = MedicineFormController(
        name: imported.name,
        doseLabel: imported.doseLabel ?? '',
        usage: imported.usage ?? '',
        hospital: imported.hospital ?? '',
        intervalMinutes: imported.intervalMinutes,
        maxPer24h: imported.maxPer24h,
        // 一時的な薬なども含まれるため、対象にする薬は後から選んでもらう
        tracked: false,
      );

  final ImportedMedicine imported;
  final MedicineFormController fields;

  /// 上書き先の薬。null なら新しい薬として追加する。
  String? targetId;
  bool include;
  final approved = <MedicineField>{};
}

/// 読み取り結果を確認し、承認された分だけを登録する画面。
class ImportReviewScreen extends StatefulWidget {
  const ImportReviewScreen({
    super.key,
    required this.store,
    required this.found,
    this.fromAi = true,
  });

  final MedStore store;
  final List<ImportedMedicine> found;

  /// AI が写真から読んだものか。QR コードなら false。
  final bool fromAi;

  @override
  State<ImportReviewScreen> createState() => _ImportReviewScreenState();
}

class _ImportReviewScreenState extends State<ImportReviewScreen> {
  final _form = GlobalKey<FormState>();
  late final List<_Draft> _drafts = _createDrafts();

  List<_Draft> _createDrafts() {
    final seen = <String>{};
    return [
      for (final m in widget.found)
        _Draft(
          m,
          findDuplicate(m, widget.store.medicines)?.id,
          // 取り込む中で同じ薬が重なっていたら、2件目以降は選ばない状態にしておく
          seen.add(normalizeMedicineName(m.name)),
        ),
    ];
  }

  @override
  void dispose() {
    for (final d in _drafts) {
      d.fields.dispose();
    }
    super.dispose();
  }

  void _apply() {
    if (!_form.currentState!.validate()) return;
    final l = AppLocalizations.of(context);
    final store = widget.store;
    var added = 0;
    var updated = 0;
    for (final d in _drafts.where((d) => d.include)) {
      final id = d.targetId;
      if (id == null) {
        store.saveMedicine(d.fields.toMedicine(store.newId()));
        added++;
      } else if (d.approved.isNotEmpty) {
        store.saveMedicine(
          d.imported.applyTo(store.medicineById(id)!, d.approved),
        );
        updated++;
      }
    }
    final nothing = added + updated == 0;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            nothing ? l.nothingSelected : l.imported(added, updated),
          ),
        ),
      );
    if (!nothing) Navigator.pop(context, true);
  }

  (String, String, String) _describe(
    AppLocalizations l,
    MedicineField field,
    Medicine now,
    ImportedMedicine found,
  ) {
    String text(String s) => s.isEmpty ? l.notSet : s;
    String interval(int m) => formatDuration(l, Duration(minutes: m));
    return switch (field) {
      MedicineField.name => (l.labelName, now.name, found.name),
      MedicineField.dose => (
        l.labelDose,
        text(now.doseLabel),
        found.doseLabel!,
      ),
      MedicineField.usage => (l.labelUsage, text(now.usage), found.usage!),
      MedicineField.hospital => (
        l.labelHospital,
        text(now.hospital),
        found.hospital!,
      ),
      MedicineField.interval => (
        l.labelInterval,
        now.intervalMinutes == null ? l.notSet : interval(now.intervalMinutes!),
        interval(found.intervalMinutes!),
      ),
      MedicineField.max => (
        l.labelMax,
        now.maxPer24h == null ? l.notSet : l.timesCount(now.maxPer24h!),
        l.timesCount(found.maxPer24h!),
      ),
    };
  }

  List<Widget> _changes(AppLocalizations l, _Draft d, Medicine target) {
    final changes = d.imported.changesFrom(target);
    if (changes.isEmpty) return [Text(l.noChanges)];
    return [
      Text(l.approveChanges),
      for (final field in changes)
        Builder(
          builder: (context) {
            final (label, now, found) = _describe(l, field, target, d.imported);
            return CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: d.approved.contains(field),
              onChanged: (v) => setState(
                () => v! ? d.approved.add(field) : d.approved.remove(field),
              ),
              title: Text(label),
              subtitle: Text('${l.currentValue(now)}\n${l.newValue(found)}'),
            );
          },
        ),
    ];
  }

  Widget _card(AppLocalizations l, _Draft d) {
    final target = d.targetId == null
        ? null
        : widget.store.medicineById(d.targetId!);
    return Card(
      key: ObjectKey(d),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: d.include,
              onChanged: (v) => setState(() => d.include = v!),
              title: Text(
                d.imported.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (d.include) ...[
              const SizedBox(height: 8),
              // 表記が違って別の薬と判定された場合に、手で上書き先を選べるようにする
              DropdownMenu<String?>(
                expandedInsets: EdgeInsets.zero,
                requestFocusOnTap: false,
                label: Text(l.importTarget),
                initialSelection: d.targetId,
                onSelected: (id) => setState(() {
                  d.targetId = id;
                  d.approved.clear();
                }),
                dropdownMenuEntries: [
                  DropdownMenuEntry(value: null, label: l.targetNew),
                  for (final m in widget.store.medicines)
                    DropdownMenuEntry(
                      value: m.id,
                      label: l.targetExisting(m.name),
                    ),
                ],
              ),
              const SizedBox(height: 16),
              if (target != null)
                ..._changes(l, d, target)
              else ...[
                if (d.imported.intervalMinutes == null)
                  ValueListenableBuilder(
                    valueListenable: d.fields.tracked,
                    builder: (_, tracked, _) => tracked
                        ? Padding(
                            padding: const EdgeInsets.only(bottom: 16),
                            child: Text(l.intervalMissing),
                          )
                        : const SizedBox.shrink(),
                  ),
                MedicineFormFields(controller: d.fields),
              ],
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.reviewTitle)),
      // ListView だと画面外の入力欄が検証されないため、すべて組み立てておく
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Form(
          key: _form,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
                child: Text(
                  '${widget.fromAi ? l.reviewNote : l.reviewNoteQr}\n'
                  '${l.importUntrackedNote}',
                ),
              ),
              for (final d in _drafts) _card(l, d),
              FilledButton(onPressed: _apply, child: Text(l.applyImport)),
            ],
          ),
        ),
      ),
    );
  }
}

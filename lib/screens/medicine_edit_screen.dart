import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/medicine.dart';
import '../services/gemini_service.dart';
import '../services/med_store.dart';
import '../widgets/medicine_form.dart';
import 'settings_screen.dart';

/// 薬の追加・編集。
class MedicineEditScreen extends StatefulWidget {
  const MedicineEditScreen({
    super.key,
    required this.store,
    required this.gemini,
    this.medicine,
    this.track,
  });

  final MedStore store;
  final GeminiService gemini;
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
    summary: _old?.summary ?? '',
    intervalMinutes: _old?.intervalMinutes,
    maxPer24h: _old?.maxPer24h,
    tracked: widget.track ?? _old?.tracked ?? true,
  );

  bool _asking = false;

  @override
  void dispose() {
    _fields.dispose();
    super.dispose();
  }

  void _save() {
    final invalid = _form.currentState!.validateGranularly();
    if (invalid.isNotEmpty) {
      // 画面の外にある欄のエラーに気付けるよう、そこまで戻す
      Scrollable.ensureVisible(
        invalid.first.context,
        alignment: 0.3,
        duration: const Duration(milliseconds: 200),
      );
      return;
    }
    widget.store.saveMedicine(
      _fields.toMedicine(_old?.id ?? widget.store.newId()),
    );
    Navigator.pop(context);
  }

  void _notify(String message, {SnackBarAction? action}) =>
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(persist: false, content: Text(message), action: action),
        );

  /// 薬の名前から AI に概要を作らせ、確認してもらってから欄に入れる。
  Future<void> _askSummary() async {
    final l = AppLocalizations.of(context);
    final name = _fields.name.text.trim();
    if (name.isEmpty) return _notify(l.errName);
    setState(() => _asking = true);
    MedicineSummary? summary;
    try {
      if ((await widget.gemini.getApiKey()).isEmpty) {
        if (!mounted) return;
        return _notify(
          l.noApiKey,
          action: SnackBarAction(
            label: l.openSettings,
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute<void>(
                builder: (_) => SettingsScreen(gemini: widget.gemini),
              ),
            ),
          ),
        );
      }
      summary = await widget.gemini.summarize(name, language: l.aiLanguage);
    } catch (e) {
      if (mounted) _notify('${l.summaryFailed}\n$e');
      return;
    } finally {
      if (mounted) setState(() => _asking = false);
    }
    if (!mounted) return;
    if (summary == null) return _notify(l.summaryUnknown(name));

    // あとで見返したときも AI が書いたと分かるよう、印を付けて保存する
    final text = [
      l.summaryByAi,
      summary.effect,
      if (summary.cautions.isNotEmpty)
        '${l.summaryCautions}\n${summary.cautions}',
      if (summary.sideEffects.isNotEmpty)
        '${l.summarySideEffects}\n${summary.sideEffects}',
    ].join('\n\n');
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(name),
        scrollable: true,
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(text),
            const SizedBox(height: 16),
            Text(
              _fields.summary.text.trim().isEmpty
                  ? l.summaryNote
                  : '${l.summaryNote}\n${l.summaryOverwrite}',
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.applyImport),
          ),
        ],
      ),
    );
    if (ok == true && mounted) _fields.summary.text = text;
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
        // ListView だと画面外の入力欄が検証されないため、すべて組み立てておく
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MedicineFormFields(controller: _fields),
              const SizedBox(height: 16),
              TextFormField(
                controller: _fields.summary,
                minLines: 3,
                maxLines: null,
                decoration: InputDecoration(
                  labelText: l.fieldSummary,
                  alignLabelWithHint: true,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _asking ? null : _askSummary,
                icon: _asking
                    ? const SizedBox.square(
                        dimension: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_awesome),
                label: Text(_asking ? l.summaryAsking : l.askSummary),
              ),
              const SizedBox(height: 4),
              Text(
                '${l.summaryPrivacy}${l.summaryNote}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              const SizedBox(height: 16),
              Text(l.disclaimer, style: Theme.of(context).textTheme.bodySmall),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: FilledButton(onPressed: _save, child: Text(l.save)),
      ),
    );
  }
}

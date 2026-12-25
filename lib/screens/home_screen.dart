import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../dialogs/pick_past_time.dart';
import '../l10n/app_localizations.dart';
import '../models/medicine.dart';
import '../services/format.dart';
import '../services/gemini_service.dart';
import '../services/med_store.dart';
import '../widgets/medicine_card.dart';
import 'medicine_edit_screen.dart';
import 'medicine_import_screen.dart';
import 'qr_scan_screen.dart';
import 'settings_screen.dart';

/// 薬ごとの投与 OK / NG と残り時間を出し、投与を記録する画面。
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.store, required this.gemini});

  final MedStore store;
  final GeminiService gemini;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    // 残り時間と OK / NG の切り替わりを追従させる
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  void _edit([Medicine? medicine, bool? track]) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => MedicineEditScreen(
        store: widget.store,
        medicine: medicine,
        track: track,
      ),
    ),
  );

  /// 対象にする。間隔が未設定なら判定できないので、編集画面で入力してもらう。
  void _track(Medicine m) {
    if (m.intervalMinutes == null) {
      _edit(m, true);
    } else {
      widget.store.saveMedicine(m.copyWith(tracked: true));
    }
  }

  void _scanQr() => Navigator.push(
    context,
    MaterialPageRoute<void>(builder: (_) => QrScanScreen(store: widget.store)),
  );

  void _import(ImageSource source) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => MedicineImportScreen(
        store: widget.store,
        gemini: widget.gemini,
        source: source,
      ),
    ),
  );

  void _settings() => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => SettingsScreen(gemini: widget.gemini),
    ),
  );

  Future<void> _takeNow(Medicine m) async {
    final now = DateTime.now();
    final status = widget.store.statusOf(m, now);
    if (!status.canTake) {
      final l = AppLocalizations.of(context);
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.warning_amber_rounded),
          title: Text(l.ngConfirmTitle),
          content: Text(
            l.ngConfirmBody(
              m.name,
              formatWhen(l, status.nextAllowed!, now),
              formatRemaining(l, status.remaining),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: Text(l.recordAnyway),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(l.cancel),
            ),
          ],
        ),
      );
      if (ok != true || !mounted) return;
    }
    _record(m, DateTime.now());
  }

  /// 既に投与した事実の記録なので、OK / NG の確認は挟まない。
  Future<void> _takeAt(Medicine m) async {
    final time = await pickPastTime(context, DateTime.now());
    if (time != null && mounted) _record(m, time);
  }

  void _record(Medicine m, DateTime time) {
    final l = AppLocalizations.of(context);
    final store = widget.store;
    final dose = store.recordDose(m.id, time);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          content: Text(
            l.recorded(m.name, formatWhen(l, time, DateTime.now())),
          ),
          action: SnackBarAction(
            label: l.undo,
            onPressed: () => store.deleteDose(dose.id),
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final medicines = widget.store.medicines;
    final tracked = medicines.where((m) => m.canEvaluate).toList();
    final untracked = medicines.where((m) => !m.canEvaluate).toList();
    final now = DateTime.now();
    return Scaffold(
      appBar: AppBar(
        title: const Text('MedLifeHack'),
        actions: [
          if (medicines.isNotEmpty)
            PopupMenuButton<VoidCallback>(
              tooltip: l.addMedicine,
              icon: const Icon(Icons.add),
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                PopupMenuItem(value: _edit, child: Text(l.addManually)),
                PopupMenuItem(value: _scanQr, child: Text(l.importQr)),
                PopupMenuItem(
                  value: () => _import(ImageSource.camera),
                  child: Text(l.importCamera),
                ),
                PopupMenuItem(
                  value: () => _import(ImageSource.gallery),
                  child: Text(l.importGallery),
                ),
              ],
            ),
          IconButton(
            onPressed: _settings,
            tooltip: l.settings,
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: medicines.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l.emptyMedicines, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _edit,
                      icon: const Icon(Icons.add),
                      label: Text(l.addMedicine),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: _scanQr,
                      icon: const Icon(Icons.qr_code_scanner),
                      label: Text(l.importQr),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => _import(ImageSource.camera),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: Text(l.importCamera),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => _import(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(l.importGallery),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                if (tracked.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: Text(l.noTracked),
                  ),
                for (final m in tracked)
                  MedicineCard(
                    key: ValueKey(m.id),
                    medicine: m,
                    status: widget.store.statusOf(m, now),
                    onTakeNow: () => _takeNow(m),
                    onTakeAt: () => _takeAt(m),
                    onEdit: () => _edit(m),
                  ),
                if (untracked.isNotEmpty) ...[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l.untrackedTitle,
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(
                          l.untrackedBody,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  for (final m in untracked)
                    ListTile(
                      key: ValueKey(m.id),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 8),
                      title: Text(m.name),
                      subtitle: Text(
                        [
                          m.doseLabel,
                          m.usage,
                        ].where((s) => s.isNotEmpty).join(' ・ '),
                      ),
                      onTap: () => _edit(m),
                      trailing: Switch(
                        value: false,
                        onChanged: (_) => _track(m),
                      ),
                    ),
                ],
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    l.disclaimer,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
    );
  }
}

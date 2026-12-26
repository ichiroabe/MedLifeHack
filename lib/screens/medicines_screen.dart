import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/app_localizations.dart';
import '../models/dose_group.dart';
import '../models/medicine.dart';
import '../services/format.dart';
import '../services/gemini_service.dart';
import '../services/med_store.dart';
import 'group_edit_screen.dart';
import 'medicine_edit_screen.dart';
import 'medicine_import_screen.dart';
import 'qr_scan_screen.dart';
import 'settings_screen.dart';

/// 薬とグループの登録・編集をする画面。投与の記録は [HomeScreen] で行う。
class MedicinesScreen extends StatelessWidget {
  const MedicinesScreen({super.key, required this.store, required this.gemini});

  final MedStore store;
  final GeminiService gemini;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final medicines = store.medicines;

    void open(Widget screen) => Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (_) => screen),
    );
    void edit([Medicine? m, bool? track]) => open(
      MedicineEditScreen(
        store: store,
        gemini: gemini,
        medicine: m,
        track: track,
      ),
    );
    void editGroup([DoseGroup? g]) =>
        open(GroupEditScreen(store: store, group: g));
    void scanQr() => open(QrScanScreen(store: store));
    void import(ImageSource source) => open(
      MedicineImportScreen(store: store, gemini: gemini, source: source),
    );

    /// 間隔が未設定なら判定できないので、編集画面で入力してもらう。
    void track(Medicine m, bool on) => on && m.intervalMinutes == null
        ? edit(m, true)
        : store.saveMedicine(m.copyWith(tracked: on));

    String groupNames(Medicine m) {
      final names = [
        for (final g in store.groups)
          if (g.medicineIds.contains(m.id)) g.name,
      ];
      return names.isEmpty ? l.noGroup : names.join('、');
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(l.navMedicines),
        actions: [
          if (medicines.isNotEmpty)
            PopupMenuButton<VoidCallback>(
              tooltip: l.addMedicine,
              icon: const Icon(Icons.add),
              onSelected: (action) => action(),
              itemBuilder: (_) => [
                PopupMenuItem(value: edit, child: Text(l.addManually)),
                PopupMenuItem(value: scanQr, child: Text(l.importQr)),
                PopupMenuItem(
                  value: () => import(ImageSource.camera),
                  child: Text(l.importCamera),
                ),
                PopupMenuItem(
                  value: () => import(ImageSource.gallery),
                  child: Text(l.importGallery),
                ),
              ],
            ),
          IconButton(
            onPressed: () => open(SettingsScreen(gemini: gemini)),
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
                      onPressed: edit,
                      icon: const Icon(Icons.add),
                      label: Text(l.addMedicine),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: scanQr,
                      icon: const Icon(Icons.qr_code_scanner),
                      label: Text(l.importQr),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => import(ImageSource.camera),
                      icon: const Icon(Icons.photo_camera_outlined),
                      label: Text(l.importCamera),
                    ),
                    const SizedBox(height: 8),
                    OutlinedButton.icon(
                      onPressed: () => import(ImageSource.gallery),
                      icon: const Icon(Icons.photo_library_outlined),
                      label: Text(l.importGallery),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(l.groups, style: text.titleMedium),
                Text(l.groupsBody, style: text.bodySmall),
                for (final g in store.groups)
                  ListTile(
                    key: ValueKey(g.id),
                    contentPadding: EdgeInsets.zero,
                    title: Text(g.name),
                    subtitle: Text(
                      [
                        for (final id in g.medicineIds)
                          ?store.medicineById(id)?.name,
                      ].join('、'),
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => editGroup(g),
                  ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: editGroup,
                  icon: const Icon(Icons.add),
                  label: Text(l.addGroup),
                ),
                const SizedBox(height: 24),
                Text(l.navMedicines, style: text.titleMedium),
                Text(l.medicinesBody, style: text.bodySmall),
                for (final m in medicines)
                  ListTile(
                    key: ValueKey(m.id),
                    contentPadding: EdgeInsets.zero,
                    title: Text(m.name),
                    subtitle: Text(
                      [
                        [
                          m.doseLabel,
                          m.usage,
                          if (m.intervalMinutes != null)
                            l.intervalInfo(formatDuration(l, m.interval)),
                        ].where((s) => s.isNotEmpty).join(' ・ '),
                        if (m.hospital.isNotEmpty) l.prescribedBy(m.hospital),
                        groupNames(m),
                      ].where((s) => s.isNotEmpty).join('\n'),
                    ),
                    onTap: () => edit(m),
                    trailing: Switch(
                      value: m.canEvaluate,
                      onChanged: (on) => track(m, on),
                    ),
                  ),
              ],
            ),
    );
  }
}

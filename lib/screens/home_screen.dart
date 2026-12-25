import 'dart:async';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../dialogs/pick_past_time.dart';
import '../l10n/app_localizations.dart';
import '../models/dose_group.dart';
import '../models/medicine.dart';
import '../services/format.dart';
import '../services/gemini_service.dart';
import '../services/med_store.dart';
import '../widgets/group_card.dart';
import '../widgets/medicine_card.dart';
import 'group_edit_screen.dart';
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

  void _editGroup([DoseGroup? group]) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => GroupEditScreen(store: widget.store, group: group),
    ),
  );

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
    _record(m.name, [m], DateTime.now());
  }

  /// 既に投与した事実の記録なので、OK / NG の確認は挟まない。
  Future<void> _takeAt(Medicine m) async {
    final time = await pickPastTime(context, DateTime.now());
    if (time != null && mounted) _record(m.name, [m], time);
  }

  List<Medicine> _membersOf(DoseGroup g) => [
    for (final id in g.medicineIds) ?widget.store.medicineById(id),
  ];

  /// グループの薬をまとめて記録する。NG の薬があれば、その扱いを選んでもらう。
  Future<void> _takeGroupNow(DoseGroup g) async {
    final now = DateTime.now();
    var members = _membersOf(g);
    final ng = [
      for (final m in members)
        if (m.canEvaluate)
          if (widget.store.statusOf(m, now) case final s when !s.canTake)
            (m, s),
    ];
    if (ng.isNotEmpty) {
      final l = AppLocalizations.of(context);
      final rest = members.where((m) => ng.every((n) => n.$1.id != m.id));
      final chosen = await showDialog<List<Medicine>>(
        context: context,
        builder: (context) => AlertDialog(
          icon: const Icon(Icons.warning_amber_rounded),
          title: Text(l.groupNgTitle),
          scrollable: true,
          content: Text(
            [
              for (final (m, s) in ng)
                '${m.name}\n　${l.nextAt(formatWhen(l, s.nextAllowed!, now))}'
                    '（${l.remaining(formatRemaining(l, s.remaining))}）',
            ].join('\n'),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, members),
              child: Text(l.recordAll),
            ),
            if (rest.isNotEmpty)
              FilledButton(
                onPressed: () => Navigator.pop(context, rest.toList()),
                child: Text(l.recordExceptNg),
              ),
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(l.cancel),
            ),
          ],
        ),
      );
      if (chosen == null || !mounted) return;
      members = chosen;
    }
    _record(g.name, members, DateTime.now(), group: true);
  }

  Future<void> _takeGroupAt(DoseGroup g) async {
    final time = await pickPastTime(context, DateTime.now());
    if (time != null && mounted) {
      _record(g.name, _membersOf(g), time, group: true);
    }
  }

  void _record(
    String name,
    List<Medicine> medicines,
    DateTime time, {
    bool group = false,
  }) {
    final l = AppLocalizations.of(context);
    final store = widget.store;
    final doses = store.recordDoses(medicines.map((m) => m.id), time);
    final when = formatWhen(l, time, DateTime.now());
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          content: Text(
            group
                ? l.groupRecorded(name, doses.length, when)
                : l.recorded(name, when),
          ),
          action: SnackBarAction(
            label: l.undo,
            onPressed: () => store.deleteDoses(doses.map((d) => d.id)),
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
                PopupMenuItem(value: _editGroup, child: Text(l.addGroup)),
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
                for (final g in widget.store.groups)
                  GroupCard(
                    key: ValueKey(g.id),
                    name: g.name,
                    members: [
                      for (final m in _membersOf(g))
                        (
                          m,
                          m.canEvaluate ? widget.store.statusOf(m, now) : null,
                          widget.store.doseTimes(medicineId: m.id).firstOrNull,
                        ),
                    ],
                    now: now,
                    onTakeNow: () => _takeGroupNow(g),
                    onTakeAt: () => _takeGroupAt(g),
                    onEdit: () => _editGroup(g),
                  ),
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

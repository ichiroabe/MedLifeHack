import 'dart:async';

import 'package:flutter/material.dart';

import '../dialogs/pick_past_time.dart';
import '../l10n/app_localizations.dart';
import '../models/dose_group.dart';
import '../models/medicine.dart';
import '../services/format.dart';
import '../services/gemini_service.dart';
import '../services/med_store.dart';
import '../widgets/group_card.dart';
import 'medicine_edit_screen.dart';

/// グループごとに薬の投与 OK / NG と残り時間を出し、投与を記録する画面。
///
/// 登録や編集は [MedicinesScreen] に分けている。薬をタップしたときだけ、
/// その薬の編集画面を直接開く。
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.store,
    required this.gemini,
    required this.onManage,
  });

  final MedStore store;
  final GeminiService gemini;

  /// 薬とグループの登録画面へ移る。
  final VoidCallback onManage;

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

  void _open(Medicine m) => Navigator.push(
    context,
    MaterialPageRoute<void>(
      builder: (_) => MedicineEditScreen(
        store: widget.store,
        gemini: widget.gemini,
        medicine: m,
      ),
    ),
  );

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
              child: Text(rest.isEmpty ? l.recordAnyway : l.recordAll),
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
    _record(g.name, members, DateTime.now());
  }

  /// 既に投与した事実の記録なので、OK / NG の確認は挟まない。
  Future<void> _takeGroupAt(DoseGroup g) async {
    final time = await pickPastTime(context, DateTime.now());
    if (time != null && mounted) {
      _record(g.name, _membersOf(g), time);
    }
  }

  void _record(String name, List<Medicine> medicines, DateTime time) {
    final l = AppLocalizations.of(context);
    final store = widget.store;
    final doses = store.recordDoses(medicines.map((m) => m.id), time);
    final when = formatWhen(l, time, DateTime.now());
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          persist: false,
          content: Text(l.groupRecorded(name, doses.length, when)),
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
    final store = widget.store;
    final groups = store.groups;
    final now = DateTime.now();
    // 判定する設定なのにグループに無い薬は、記録し忘れにつながるので知らせる
    final ungrouped = store.medicines.where(
      (m) =>
          m.canEvaluate && groups.every((g) => !g.medicineIds.contains(m.id)),
    );
    return Scaffold(
      appBar: AppBar(title: const Text('MedLifeHack')),
      body: groups.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      store.medicines.isEmpty
                          ? l.homeNoMedicine
                          : l.homeNoGroup,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: widget.onManage,
                      child: Text(l.openMedicines),
                    ),
                  ],
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(12),
              children: [
                for (final g in groups)
                  GroupCard(
                    key: ValueKey(g.id),
                    name: g.name,
                    members: [
                      for (final m in _membersOf(g))
                        (
                          m,
                          m.canEvaluate ? store.statusOf(m, now) : null,
                          store.doseTimes(medicineId: m.id).firstOrNull,
                        ),
                    ],
                    now: now,
                    onTakeNow: () => _takeGroupNow(g),
                    onTakeAt: () => _takeGroupAt(g),
                    onOpen: _open,
                  ),
                if (ungrouped.isNotEmpty)
                  ListTile(
                    leading: const Icon(Icons.info_outline),
                    title: Text(l.ungrouped),
                    subtitle: Text(ungrouped.map((m) => m.name).join('、')),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: widget.onManage,
                  ),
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

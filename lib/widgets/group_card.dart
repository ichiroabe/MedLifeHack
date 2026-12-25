import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/medicine.dart';
import '../services/dose_status.dart';
import '../services/format.dart';

/// グループ1つ分のカード。薬ごとの状態を並べ、まとめて記録するボタンを出す。
class GroupCard extends StatelessWidget {
  const GroupCard({
    super.key,
    required this.name,
    required this.members,
    required this.now,
    required this.onTakeNow,
    required this.onTakeAt,
    required this.onEdit,
  });

  final String name;

  /// 薬と、その状態・前回の投与。判定の対象外の薬は状態が null。
  final List<(Medicine, DoseStatus?, DateTime?)> members;
  final DateTime now;
  final VoidCallback onTakeNow;
  final VoidCallback onTakeAt;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final colors = Theme.of(context).colorScheme;
    final anyNg = members.any((m) => m.$2?.canTake == false);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(name, style: text.titleLarge)),
                IconButton(
                  onPressed: onEdit,
                  tooltip: l.editGroup,
                  icon: const Icon(Icons.edit_outlined),
                ),
              ],
            ),
            for (final (m, status, last) in members)
              ListTile(
                contentPadding: EdgeInsets.zero,
                dense: true,
                leading: switch (status?.canTake) {
                  null => Icon(Icons.remove, color: colors.outline),
                  true => const Icon(Icons.check_circle, color: Colors.green),
                  false => Icon(Icons.block, color: colors.error),
                },
                title: Text(
                  [m.name, m.doseLabel].where((s) => s.isNotEmpty).join('  '),
                  style: text.bodyLarge,
                ),
                subtitle: Text(
                  [
                    if (status == null)
                      l.notEvaluated
                    else if (status.canTake)
                      l.statusOk
                    else
                      '${l.statusNg} '
                          '${l.remaining(formatRemaining(l, status.remaining))}',
                    if (last != null)
                      '${l.lastDoseLabel} ${formatWhen(l, last, now)}',
                  ].join(' ・ '),
                ),
              ),
            const SizedBox(height: 8),
            // NG の薬があるときは押し間違えないよう目立たせない
            if (anyNg)
              OutlinedButton.icon(
                onPressed: onTakeNow,
                icon: const Icon(Icons.done_all),
                label: Text(l.takeGroupNow(members.length)),
              )
            else
              FilledButton.icon(
                onPressed: onTakeNow,
                icon: const Icon(Icons.done_all),
                label: Text(l.takeGroupNow(members.length)),
              ),
            TextButton(onPressed: onTakeAt, child: Text(l.takeAt)),
          ],
        ),
      ),
    );
  }
}

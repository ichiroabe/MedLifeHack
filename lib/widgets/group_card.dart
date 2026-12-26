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
    required this.onOpen,
  });

  final String name;

  /// 薬と、その状態・前回の投与。判定しない薬は状態が null。
  final List<(Medicine, DoseStatus?, DateTime?)> members;
  final DateTime now;
  final VoidCallback onTakeNow;
  final VoidCallback onTakeAt;

  /// 薬をタップしたとき。
  final ValueChanged<Medicine> onOpen;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final label = Text(
      members.length == 1 ? l.takeNow : l.takeGroupNow(members.length),
    );
    const icon = Icon(Icons.done_all);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(name, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            for (final (m, status, last) in members)
              _Member(
                medicine: m,
                status: status,
                last: last,
                now: now,
                onTap: () => onOpen(m),
              ),
            const SizedBox(height: 4),
            // NG の薬があるときは押し間違えないよう目立たせない
            if (members.any((m) => m.$2?.canTake == false))
              OutlinedButton.icon(
                onPressed: onTakeNow,
                icon: icon,
                label: label,
              )
            else
              FilledButton.icon(onPressed: onTakeNow, icon: icon, label: label),
            TextButton(onPressed: onTakeAt, child: Text(l.takeAt)),
          ],
        ),
      ),
    );
  }
}

/// 薬1つ分の、投与 OK / NG・残り時間・前回からの経過。
class _Member extends StatelessWidget {
  const _Member({
    required this.medicine,
    required this.status,
    required this.last,
    required this.now,
    required this.onTap,
  });

  final Medicine medicine;
  final DoseStatus? status;
  final DateTime? last;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final dark = theme.brightness == Brightness.dark;
    final s = status;
    final (bg, fg) = switch ((s?.canTake, dark)) {
      (null, _) => (
        theme.colorScheme.surfaceContainerHighest,
        theme.colorScheme.onSurfaceVariant,
      ),
      (true, false) => (const Color(0xFFDDF3DF), const Color(0xFF0A5216)),
      (true, true) => (const Color(0xFF12391A), const Color(0xFFB4EDBC)),
      (false, false) => (const Color(0xFFFBE1E0), const Color(0xFF8A1719)),
      (false, true) => (const Color(0xFF4A1A1B), const Color(0xFFFFC9C7)),
    };
    final (icon, label) = switch (s?.canTake) {
      null => (Icons.remove, l.notEvaluated),
      true => (Icons.check_circle, l.statusOk),
      false => (
        Icons.block,
        '${l.statusNg}  ${l.remaining(formatRemaining(l, s!.remaining))}',
      ),
    };
    final elapsed = last == null ? null : now.difference(last!);
    final max = medicine.maxPer24h;
    final small = text.bodyMedium?.copyWith(color: fg);
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      color: bg,
      elevation: 0,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      [
                        medicine.name,
                        medicine.doseLabel,
                      ].where((s) => s.isNotEmpty).join('  '),
                      style: text.titleMedium?.copyWith(color: fg),
                    ),
                    if (medicine.hospital.isNotEmpty)
                      Text(l.prescribedBy(medicine.hospital), style: small),
                    Row(
                      children: [
                        Icon(icon, color: fg, size: 20),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            label,
                            style: text.titleLarge?.copyWith(
                              color: fg,
                              fontWeight: s == null ? null : FontWeight.bold,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (s != null && !s.canTake)
                      Text(
                        [
                          l.nextAt(formatWhen(l, s.nextAllowed!, now)),
                          if (s.reason == BlockReason.dailyLimit) l.reasonLimit,
                        ].join('\n'),
                        style: small,
                      ),
                    Text(
                      last == null
                          ? l.noDoseYet
                          : [
                              '${l.elapsedLabel} ${formatDuration(l, elapsed!.isNegative ? Duration.zero : elapsed)}'
                                  ' (${formatWhen(l, last!, now)})',
                              if (s != null)
                                '${l.count24hLabel} ${max == null ? l.count24h(s.countLast24h) : l.count24hMax(s.countLast24h, max)}',
                            ].join(' ・ '),
                      style: small,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: fg),
            ],
          ),
        ),
      ),
    );
  }
}

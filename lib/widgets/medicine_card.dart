import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/medicine.dart';
import '../services/dose_status.dart';
import '../services/format.dart';

/// 薬1つ分のカード。投与 OK / NG・残り時間・前回からの経過を表示する。
class MedicineCard extends StatelessWidget {
  const MedicineCard({
    super.key,
    required this.medicine,
    required this.status,
    required this.onTakeNow,
    required this.onTakeAt,
    required this.onEdit,
  });

  final Medicine medicine;
  final DoseStatus status;
  final VoidCallback onTakeNow;
  final VoidCallback onTakeAt;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final last = status.lastDose;
    final max = medicine.maxPer24h;
    final subtitle = [
      if (medicine.doseLabel.isNotEmpty) medicine.doseLabel,
      l.intervalInfo(formatDuration(l, medicine.interval)),
      if (medicine.usage.isNotEmpty) medicine.usage,
    ].join(' ・ ');

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(medicine.name, style: text.titleLarge),
                      Text(subtitle, style: text.bodySmall),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: onEdit,
                  tooltip: l.editMedicine,
                  icon: const Icon(Icons.edit_outlined),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _StatusBanner(status: status),
            const SizedBox(height: 12),
            if (last == null)
              Text(l.noDoseYet)
            else
              Wrap(
                spacing: 24,
                runSpacing: 8,
                children: [
                  _Fact(l.elapsedLabel, formatDuration(l, status.elapsed!)),
                  _Fact(l.lastDoseLabel, formatWhen(l, last, status.now)),
                  _Fact(
                    l.count24hLabel,
                    max == null
                        ? l.count24h(status.countLast24h)
                        : l.count24hMax(status.countLast24h, max),
                  ),
                ],
              ),
            const SizedBox(height: 12),
            // NG のときは押し間違えないよう目立たせない
            if (status.canTake)
              FilledButton.icon(
                onPressed: onTakeNow,
                icon: const Icon(Icons.check),
                label: Text(l.takeNow),
              )
            else
              OutlinedButton.icon(
                onPressed: onTakeNow,
                icon: const Icon(Icons.check),
                label: Text(l.takeNow),
              ),
            TextButton(onPressed: onTakeAt, child: Text(l.takeAt)),
          ],
        ),
      ),
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.status});

  final DoseStatus status;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ok = status.canTake;
    final (bg, fg) = switch ((ok, dark)) {
      (true, false) => (const Color(0xFFDDF3DF), const Color(0xFF0A5216)),
      (true, true) => (const Color(0xFF12391A), const Color(0xFFB4EDBC)),
      (false, false) => (const Color(0xFFFBE1E0), const Color(0xFF8A1719)),
      (false, true) => (const Color(0xFF4A1A1B), const Color(0xFFFFC9C7)),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(ok ? Icons.check_circle : Icons.block, color: fg),
                  const SizedBox(width: 8),
                  Text(
                    ok ? l.statusOk : l.statusNg,
                    style: text.headlineSmall?.copyWith(
                      color: fg,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              if (!ok)
                Text(
                  l.remaining(formatRemaining(l, status.remaining)),
                  style: text.titleLarge?.copyWith(color: fg),
                ),
            ],
          ),
          if (!ok) ...[
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: status.progress,
              color: fg,
              backgroundColor: fg.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(4),
            ),
            const SizedBox(height: 8),
            Text(
              l.nextAt(formatWhen(l, status.nextAllowed!, status.now)),
              style: text.bodyMedium?.copyWith(color: fg),
            ),
            if (status.reason == BlockReason.dailyLimit)
              Text(l.reasonLimit, style: text.bodyMedium?.copyWith(color: fg)),
          ],
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text.bodySmall),
        Text(value, style: text.titleMedium),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../l10n/app_localizations.dart';
import '../services/dose_stats.dart';
import '../services/format.dart';
import '../services/med_store.dart';
import '../widgets/count_bar_chart.dart';

/// 日・週・月ごとの投与回数と時間帯のグラフ。
class StatsScreen extends StatefulWidget {
  const StatsScreen({super.key, required this.store});

  final MedStore store;

  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  StatsRange _range = StatsRange.containing(StatsPeriod.week, DateTime.now());
  String? _medicineId;

  String _rangeLabel(AppLocalizations l) {
    switch (_range.period) {
      case StatsPeriod.day:
        return DateFormat.yMMMEd(l.localeName).format(_range.start);
      case StatsPeriod.week:
        return '${formatDate(l, _range.start)} – '
            '${formatDate(l, _range.days.last)}';
      case StatsPeriod.month:
        return DateFormat.yMMMM(l.localeName).format(_range.start);
    }
  }

  List<CountBar> _hourBars(AppLocalizations l, List<int> counts) => [
    for (var h = 0; h < 24; h++)
      CountBar(
        axisLabel: h % 6 == 0 ? '$h' : '',
        name: l.hourRange(h),
        count: counts[h],
      ),
  ];

  List<CountBar> _dayBars(AppLocalizations l, List<int> counts) {
    final days = _range.days;
    final week = _range.period == StatsPeriod.week;
    return [
      for (var i = 0; i < days.length; i++)
        CountBar(
          axisLabel: week
              ? DateFormat.E(l.localeName).format(days[i])
              : (i == 0 || (i + 1) % 5 == 0 ? '${i + 1}' : ''),
          name: formatDate(l, days[i]),
          count: counts[i],
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final now = DateTime.now();
    final times = widget.store
        .doseTimes(medicineId: _medicineId)
        .where(_range.contains)
        .toList();
    final byHour = _range.countByHour(times);
    var peak = 0;
    for (var h = 1; h < 24; h++) {
      if (byHour[h] > byHour[peak]) peak = h;
    }
    // 期間や薬を切り替えたら、棒の選択を引き継がない
    final chartKey = '${_range.period}/${_range.start}/$_medicineId';

    return Scaffold(
      appBar: AppBar(title: Text(l.navStats)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<StatsPeriod>(
            segments: [
              ButtonSegment(value: StatsPeriod.day, label: Text(l.periodDay)),
              ButtonSegment(value: StatsPeriod.week, label: Text(l.periodWeek)),
              ButtonSegment(
                value: StatsPeriod.month,
                label: Text(l.periodMonth),
              ),
            ],
            selected: {_range.period},
            onSelectionChanged: (s) => setState(() {
              // 今を含む期間を見ていたなら、切り替え後も今を含む期間にする
              final base = _range.contains(now) ? now : _range.start;
              _range = StatsRange.containing(s.first, base);
            }),
          ),
          const SizedBox(height: 12),
          DropdownMenu<String?>(
            expandedInsets: EdgeInsets.zero,
            initialSelection: _medicineId,
            requestFocusOnTap: false,
            onSelected: (id) => setState(() => _medicineId = id),
            dropdownMenuEntries: [
              DropdownMenuEntry(value: null, label: l.allMedicines),
              for (final m in widget.store.medicines)
                DropdownMenuEntry(value: m.id, label: m.name),
            ],
          ),
          Row(
            children: [
              IconButton(
                onPressed: () => setState(() => _range = _range.previous),
                tooltip: l.previousPeriod,
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  _rangeLabel(l),
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              IconButton(
                onPressed: _range.end.isAfter(now)
                    ? null
                    : () => setState(() => _range = _range.next),
                tooltip: l.nextPeriod,
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (times.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 64),
              child: Center(child: Text(l.noData)),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: _Stat(l.totalDoses, l.timesCount(times.length)),
                ),
                Expanded(child: _Stat(l.peakHour, l.hourRange(peak))),
              ],
            ),
            const SizedBox(height: 24),
            if (_range.period != StatsPeriod.day) ...[
              CountBarChart(
                key: ValueKey('day/$chartKey'),
                title: l.chartByDay,
                bars: _dayBars(l, _range.countByDay(times)),
              ),
              const SizedBox(height: 16),
            ],
            CountBarChart(
              key: ValueKey('hour/$chartKey'),
              title: l.chartByHour,
              bars: _hourBars(l, byHour),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: text.bodySmall),
        Text(value, style: text.headlineSmall),
      ],
    );
  }
}

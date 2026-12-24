/// グラフの集計単位。
enum StatsPeriod { day, week, month }

/// 集計期間 [start, end)。日付は端末のローカル時刻で区切り、週は月曜始まり。
class StatsRange {
  const StatsRange(this.period, this.start, this.end);

  final StatsPeriod period;
  final DateTime start;
  final DateTime end;

  factory StatsRange.containing(StatsPeriod period, DateTime d) {
    // Duration の加算だと夏時間でずれるため、日付の計算で境界を求める
    switch (period) {
      case StatsPeriod.day:
        return StatsRange(
          period,
          DateTime(d.year, d.month, d.day),
          DateTime(d.year, d.month, d.day + 1),
        );
      case StatsPeriod.week:
        final monday = d.day - (d.weekday - DateTime.monday);
        return StatsRange(
          period,
          DateTime(d.year, d.month, monday),
          DateTime(d.year, d.month, monday + 7),
        );
      case StatsPeriod.month:
        return StatsRange(
          period,
          DateTime(d.year, d.month),
          DateTime(d.year, d.month + 1),
        );
    }
  }

  StatsRange get previous => StatsRange.containing(
    period,
    DateTime(start.year, start.month, start.day - 1),
  );

  StatsRange get next => StatsRange.containing(period, end);

  bool contains(DateTime t) => !t.isBefore(start) && t.isBefore(end);

  /// 期間に含まれる日の一覧。
  List<DateTime> get days {
    final result = <DateTime>[];
    for (
      var d = start;
      d.isBefore(end);
      d = DateTime(d.year, d.month, d.day + 1)
    ) {
      result.add(d);
    }
    return result;
  }

  /// 日ごとの投与回数。
  List<int> countByDay(Iterable<DateTime> times) {
    final all = days;
    final counts = List.filled(all.length, 0);
    for (final t in times.where(contains)) {
      counts[all.indexOf(DateTime(t.year, t.month, t.day))]++;
    }
    return counts;
  }

  /// 時間帯（0〜23時）ごとの投与回数。
  List<int> countByHour(Iterable<DateTime> times) {
    final counts = List.filled(24, 0);
    for (final t in times.where(contains)) {
      counts[t.hour]++;
    }
    return counts;
  }
}

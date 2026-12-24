import 'package:flutter_test/flutter_test.dart';
import 'package:medlifehack/services/dose_stats.dart';

void main() {
  test('週は月曜始まりで月をまたげる', () {
    // 2026-01-01 は木曜
    final r = StatsRange.containing(StatsPeriod.week, DateTime(2026, 1, 1, 9));
    expect(r.start, DateTime(2025, 12, 29));
    expect(r.end, DateTime(2026, 1, 5));
    expect(r.days, hasLength(7));
    expect(r.next.start, DateTime(2026, 1, 5));
    expect(r.previous.start, DateTime(2025, 12, 22));
  });

  test('月の前後移動と日数', () {
    final r = StatsRange.containing(StatsPeriod.month, DateTime(2026, 3, 31));
    expect(r.days, hasLength(31));
    expect(r.previous.start, DateTime(2026, 2));
    expect(r.previous.days, hasLength(28));
  });

  test('期間内だけを日別・時間帯別に数える', () {
    final r = StatsRange.containing(StatsPeriod.week, DateTime(2026, 1, 1));
    final times = [
      DateTime(2025, 12, 28, 23, 59), // 期間前
      DateTime(2025, 12, 29),
      DateTime(2026, 1, 1, 8, 10),
      DateTime(2026, 1, 1, 8, 50),
      DateTime(2026, 1, 5), // 期間後
    ];
    expect(r.countByDay(times), [1, 0, 0, 2, 0, 0, 0]);
    final hours = r.countByHour(times);
    expect(hours[0], 1);
    expect(hours[8], 2);
    expect(hours.reduce((a, b) => a + b), 3);
  });
}

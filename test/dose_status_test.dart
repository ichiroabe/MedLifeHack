import 'package:flutter_test/flutter_test.dart';
import 'package:medlifehack/models/medicine.dart';
import 'package:medlifehack/services/dose_status.dart';

void main() {
  const med = Medicine(id: 'a', name: 'A', intervalMinutes: 360);
  const limited = Medicine(
    id: 'b',
    name: 'B',
    intervalMinutes: 240,
    maxPer24h: 3,
  );
  final t0 = DateTime(2026, 1, 1, 8);
  DateTime at(int h, [int m = 0]) => t0.add(Duration(hours: h, minutes: m));

  test('記録が無ければ OK', () {
    final s = evaluateDose(med, [], t0);
    expect(s.canTake, isTrue);
    expect(s.elapsed, isNull);
  });

  test('間隔内は NG で、残り時間と経過時間が出る', () {
    final s = evaluateDose(med, [t0], at(2, 30));
    expect(s.canTake, isFalse);
    expect(s.reason, BlockReason.interval);
    expect(s.elapsed, const Duration(hours: 2, minutes: 30));
    expect(s.remaining, const Duration(hours: 3, minutes: 30));
    expect(s.nextAllowed, at(6));
  });

  test('間隔ちょうどで OK、1秒前は NG', () {
    expect(evaluateDose(med, [t0], at(6)).canTake, isTrue);
    expect(
      evaluateDose(med, [
        t0,
      ], at(6).subtract(const Duration(seconds: 1))).canTake,
      isFalse,
    );
  });

  test('順不同でも最新の投与を基準にする', () {
    final s = evaluateDose(med, [t0, at(10), at(5)], at(12));
    expect(s.lastDose, at(10));
    expect(s.nextAllowed, at(16));
  });

  test('間隔を満たしても24時間の上限に達していれば NG', () {
    final s = evaluateDose(limited, [t0, at(5), at(10)], at(15));
    expect(s.reason, BlockReason.dailyLimit);
    expect(s.countLast24h, 3);
    expect(s.nextAllowed, at(24));
    expect(evaluateDose(limited, [t0, at(5), at(10)], at(24)).canTake, isTrue);
  });

  test('上限の解除より間隔のほうが後なら間隔に従う', () {
    final s = evaluateDose(limited, [t0, at(5), at(23)], at(25));
    expect(s.reason, BlockReason.interval);
    expect(s.nextAllowed, at(27));
  });

  test('未来の記録があれば安全側の NG', () {
    final s = evaluateDose(med, [at(1)], t0);
    expect(s.canTake, isFalse);
    expect(s.elapsed, Duration.zero);
    expect(s.progress, 0);
  });
}

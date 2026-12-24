import '../models/medicine.dart';

/// 投与できない理由。
enum BlockReason { interval, dailyLimit }

/// ある時点での投与可否。
class DoseStatus {
  const DoseStatus({
    required this.now,
    required this.lastDose,
    required this.nextAllowed,
    required this.reason,
    required this.countLast24h,
  });

  final DateTime now;
  final DateTime? lastDose;

  /// 次に投与できる時刻。記録が無ければ null。
  final DateTime? nextAllowed;

  /// NG の場合の理由。OK なら null。
  final BlockReason? reason;
  final int countLast24h;

  bool get canTake => reason == null;

  Duration? get elapsed {
    if (lastDose == null) return null;
    final d = now.difference(lastDose!);
    return d.isNegative ? Duration.zero : d;
  }

  Duration get remaining =>
      canTake ? Duration.zero : nextAllowed!.difference(now);

  /// 前回投与から次に投与できる時刻までの進み具合 (0〜1)。
  double get progress {
    if (canTake) return 1;
    final total = nextAllowed!.difference(lastDose!).inMilliseconds;
    return total <= 0 ? 1 : (elapsed!.inMilliseconds / total).clamp(0.0, 1.0);
  }
}

/// 投与可否を判定する。[doses] は対象の薬の投与時刻（順不同）。
///
/// 「前回からの間隔」と「直近24時間の上限回数」の両方を満たしたときだけ OK。
/// 端末の時計が戻るなどして未来の記録がある場合も、無視せず安全側 (NG) に倒す。
DoseStatus evaluateDose(
  Medicine medicine,
  Iterable<DateTime> doses,
  DateTime now,
) {
  final sorted = doses.toList()..sort((a, b) => b.compareTo(a));
  const day = Duration(hours: 24);
  final count = sorted.where((t) => now.difference(t) < day).length;
  if (sorted.isEmpty) {
    return DoseStatus(
      now: now,
      lastDose: null,
      nextAllowed: null,
      reason: null,
      countLast24h: 0,
    );
  }

  var next = sorted.first.add(medicine.interval);
  var reason = BlockReason.interval;
  final max = medicine.maxPer24h;
  if (max != null && max > 0 && sorted.length >= max) {
    // max 回前の投与が24時間の枠から外れるまで待つ
    final limitUntil = sorted[max - 1].add(day);
    if (limitUntil.isAfter(next)) {
      next = limitUntil;
      reason = BlockReason.dailyLimit;
    }
  }
  return DoseStatus(
    now: now,
    lastDose: sorted.first,
    nextAllowed: next,
    reason: now.isBefore(next) ? reason : null,
    countLast24h: count,
  );
}

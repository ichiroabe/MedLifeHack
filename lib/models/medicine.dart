/// 薬の定義。
class Medicine {
  const Medicine({
    required this.id,
    required this.name,
    required this.intervalMinutes,
    this.maxPer24h,
    this.doseLabel = '',
  });

  final String id;
  final String name;

  /// 次の投与まで空ける最低時間（分）。
  final int intervalMinutes;

  /// 直近24時間あたりの上限回数。null なら上限なし。
  final int? maxPer24h;

  /// 1回量のメモ（例: 1錠）。表示のみに使う。
  final String doseLabel;

  Duration get interval => Duration(minutes: intervalMinutes);

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'intervalMinutes': intervalMinutes,
    'maxPer24h': maxPer24h,
    'doseLabel': doseLabel,
  };

  factory Medicine.fromJson(Map<String, dynamic> json) => Medicine(
    id: json['id'] as String,
    name: json['name'] as String,
    intervalMinutes: json['intervalMinutes'] as int,
    maxPer24h: json['maxPer24h'] as int?,
    doseLabel: json['doseLabel'] as String? ?? '',
  );
}

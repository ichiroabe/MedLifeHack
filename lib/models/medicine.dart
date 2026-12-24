/// 薬の定義。
class Medicine {
  const Medicine({
    required this.id,
    required this.name,
    required this.intervalMinutes,
    this.maxPer24h,
    this.doseLabel = '',
    this.usage = '',
  });

  final String id;
  final String name;

  /// 次の投与まで空ける最低時間（分）。
  final int intervalMinutes;

  /// 直近24時間あたりの上限回数。null なら上限なし。
  final int? maxPer24h;

  /// 1回量のメモ（例: 1錠）。表示のみに使う。
  final String doseLabel;

  /// 用法のメモ（例: 1日3回 毎食後）。表示のみに使う。
  final String usage;

  Duration get interval => Duration(minutes: intervalMinutes);

  Medicine copyWith({
    String? name,
    int? intervalMinutes,
    int? maxPer24h,
    String? doseLabel,
    String? usage,
  }) => Medicine(
    id: id,
    name: name ?? this.name,
    intervalMinutes: intervalMinutes ?? this.intervalMinutes,
    maxPer24h: maxPer24h ?? this.maxPer24h,
    doseLabel: doseLabel ?? this.doseLabel,
    usage: usage ?? this.usage,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'intervalMinutes': intervalMinutes,
    'maxPer24h': maxPer24h,
    'doseLabel': doseLabel,
    'usage': usage,
  };

  factory Medicine.fromJson(Map<String, dynamic> json) => Medicine(
    id: json['id'] as String,
    name: json['name'] as String,
    intervalMinutes: json['intervalMinutes'] as int,
    maxPer24h: json['maxPer24h'] as int?,
    doseLabel: json['doseLabel'] as String? ?? '',
    usage: json['usage'] as String? ?? '',
  );
}

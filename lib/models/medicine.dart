/// 薬の定義。
class Medicine {
  const Medicine({
    required this.id,
    required this.name,
    this.intervalMinutes,
    this.maxPer24h,
    this.doseLabel = '',
    this.usage = '',
    this.hospital = '',
    this.summary = '',
    this.tracked = true,
  });

  final String id;
  final String name;

  /// 次の投与まで空ける最低時間（分）。null なら未設定。
  final int? intervalMinutes;

  /// 直近24時間あたりの上限回数。null なら上限なし。
  final int? maxPer24h;

  /// 1回量のメモ（例: 1錠）。表示のみに使う。
  final String doseLabel;

  /// 用法のメモ（例: 1日3回 毎食後）。表示のみに使う。
  final String usage;

  /// 処方した医療機関のメモ（例: 工業会病院 内科）。表示のみに使う。
  final String hospital;

  /// 薬の概要（働きや注意点）のメモ。表示のみに使う。
  final String summary;

  /// 投与 OK / NG の対象にするか。
  final bool tracked;

  /// 判定できる状態か。間隔が未設定のまま OK と出さないための条件も兼ねる。
  bool get canEvaluate => tracked && intervalMinutes != null;

  Duration get interval => Duration(minutes: intervalMinutes!);

  Medicine copyWith({
    String? name,
    int? intervalMinutes,
    int? maxPer24h,
    String? doseLabel,
    String? usage,
    String? hospital,
    String? summary,
    bool? tracked,
  }) => Medicine(
    id: id,
    name: name ?? this.name,
    intervalMinutes: intervalMinutes ?? this.intervalMinutes,
    maxPer24h: maxPer24h ?? this.maxPer24h,
    doseLabel: doseLabel ?? this.doseLabel,
    usage: usage ?? this.usage,
    hospital: hospital ?? this.hospital,
    summary: summary ?? this.summary,
    tracked: tracked ?? this.tracked,
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'intervalMinutes': intervalMinutes,
    'maxPer24h': maxPer24h,
    'doseLabel': doseLabel,
    'usage': usage,
    'hospital': hospital,
    'summary': summary,
    'tracked': tracked,
  };

  factory Medicine.fromJson(Map<String, dynamic> json) => Medicine(
    id: json['id'] as String,
    name: json['name'] as String,
    intervalMinutes: json['intervalMinutes'] as int?,
    maxPer24h: json['maxPer24h'] as int?,
    doseLabel: json['doseLabel'] as String? ?? '',
    usage: json['usage'] as String? ?? '',
    // v1.5.0 以前のデータには無い
    hospital: json['hospital'] as String? ?? '',
    // v1.6.0 以前のデータには無い
    summary: json['summary'] as String? ?? '',
    // v1.1.0 以前に登録した薬は、すべて対象だった
    tracked: json['tracked'] as bool? ?? true,
  );
}

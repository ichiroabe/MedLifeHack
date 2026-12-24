/// 1回分の投与記録。
class Dose {
  const Dose({required this.id, required this.medicineId, required this.time});

  final String id;
  final String medicineId;
  final DateTime time;

  Dose copyWith({DateTime? time}) =>
      Dose(id: id, medicineId: medicineId, time: time ?? this.time);

  // タイムゾーンが変わっても経過時間がずれないよう、絶対時刻で保存する
  Map<String, dynamic> toJson() => {
    'id': id,
    'medicineId': medicineId,
    'time': time.millisecondsSinceEpoch,
  };

  factory Dose.fromJson(Map<String, dynamic> json) => Dose(
    id: json['id'] as String,
    medicineId: json['medicineId'] as String,
    time: DateTime.fromMillisecondsSinceEpoch(json['time'] as int),
  );
}

/// 同じタイミングで投与する薬のまとまり（例: 朝食後）。1つの薬が複数に入ってもよい。
class DoseGroup {
  const DoseGroup({
    required this.id,
    required this.name,
    required this.medicineIds,
  });

  final String id;
  final String name;
  final List<String> medicineIds;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'medicineIds': medicineIds,
  };

  factory DoseGroup.fromJson(Map<String, dynamic> json) => DoseGroup(
    id: json['id'] as String,
    name: json['name'] as String,
    medicineIds: (json['medicineIds'] as List).cast<String>(),
  );
}

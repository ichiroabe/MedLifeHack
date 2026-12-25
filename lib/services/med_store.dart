import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import '../models/dose.dart';
import '../models/dose_group.dart';
import '../models/medicine.dart';
import 'dose_status.dart';

/// 薬と投与記録の保管庫。端末内 (shared_preferences) にのみ保存する。
class MedStore extends ChangeNotifier {
  MedStore(this._prefs) {
    _load();
  }

  static const _key = 'medlifehack.data.v1';
  static const _brokenKey = 'medlifehack.data.broken';

  final SharedPreferences _prefs;
  final _uuid = const Uuid();
  List<Medicine> _medicines = [];
  List<Dose> _doses = [];
  List<DoseGroup> _groups = [];

  List<Medicine> get medicines => List.unmodifiable(_medicines);

  List<DoseGroup> get groups => List.unmodifiable(_groups);

  /// 新しい順の投与記録。
  List<Dose> get doses => List.unmodifiable(_doses);

  void _load() {
    final raw = _prefs.getString(_key);
    if (raw == null) return;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      final medicines = [
        for (final m in json['medicines'] as List)
          Medicine.fromJson(m as Map<String, dynamic>),
      ];
      final doses = [
        for (final d in json['doses'] as List)
          Dose.fromJson(d as Map<String, dynamic>),
      ];
      final groups = [
        // v1.3.0 以前のデータには無い
        for (final g in json['groups'] as List? ?? const [])
          DoseGroup.fromJson(g as Map<String, dynamic>),
      ];
      _medicines = medicines;
      _groups = groups;
      _doses = doses;
      _sort();
    } catch (e) {
      // 次の保存で上書きされて失われないよう、読めないデータは退避しておく
      debugPrint('保存データを読み込めませんでした: $e');
      _prefs.setString(_brokenKey, raw);
    }
  }

  void _sort() => _doses.sort((a, b) => b.time.compareTo(a.time));

  Future<void> _commit() async {
    _sort();
    notifyListeners();
    await _prefs.setString(
      _key,
      jsonEncode({
        'medicines': [for (final m in _medicines) m.toJson()],
        'doses': [for (final d in _doses) d.toJson()],
        'groups': [for (final g in _groups) g.toJson()],
      }),
    );
  }

  Medicine? medicineById(String id) {
    for (final m in _medicines) {
      if (m.id == id) return m;
    }
    return null;
  }

  Iterable<DateTime> doseTimes({String? medicineId}) => _doses
      .where((d) => medicineId == null || d.medicineId == medicineId)
      .map((d) => d.time);

  DoseStatus statusOf(Medicine m, DateTime now) =>
      evaluateDose(m, doseTimes(medicineId: m.id), now);

  String newId() => _uuid.v4();

  /// 追加または更新する。
  Future<void> saveMedicine(Medicine medicine) {
    final i = _medicines.indexWhere((m) => m.id == medicine.id);
    if (i < 0) {
      _medicines.add(medicine);
    } else {
      _medicines[i] = medicine;
    }
    return _commit();
  }

  /// 薬を、その投与記録ごと削除する。
  Future<void> deleteMedicine(String id) {
    _medicines.removeWhere((m) => m.id == id);
    _doses.removeWhere((d) => d.medicineId == id);
    _groups = [
      for (final g in _groups)
        if (g.medicineIds.any((m) => m != id))
          DoseGroup(
            id: g.id,
            name: g.name,
            medicineIds: g.medicineIds.where((m) => m != id).toList(),
          ),
    ];
    return _commit();
  }

  /// 追加または更新する。
  Future<void> saveGroup(DoseGroup group) {
    final i = _groups.indexWhere((g) => g.id == group.id);
    if (i < 0) {
      _groups.add(group);
    } else {
      _groups[i] = group;
    }
    return _commit();
  }

  /// グループだけを削除する。薬と投与記録は残る。
  Future<void> deleteGroup(String id) {
    _groups.removeWhere((g) => g.id == id);
    return _commit();
  }

  Dose recordDose(String medicineId, DateTime time) =>
      recordDoses([medicineId], time).single;

  /// 複数の薬を、同じ時刻でまとめて記録する。
  List<Dose> recordDoses(Iterable<String> medicineIds, DateTime time) {
    final doses = [
      for (final id in medicineIds)
        Dose(id: newId(), medicineId: id, time: time),
    ];
    _doses.addAll(doses);
    _commit();
    return doses;
  }

  Future<void> updateDose(Dose dose) {
    final i = _doses.indexWhere((d) => d.id == dose.id);
    if (i >= 0) _doses[i] = dose;
    return _commit();
  }

  Future<void> deleteDose(String id) => deleteDoses([id]);

  Future<void> deleteDoses(Iterable<String> ids) {
    final targets = ids.toSet();
    _doses.removeWhere((d) => targets.contains(d.id));
    return _commit();
  }

  /// 削除の取り消し。薬ごと消えている場合は戻さない。
  Future<void> restoreDose(Dose dose) async {
    if (medicineById(dose.medicineId) == null) return;
    if (_doses.any((d) => d.id == dose.id)) return;
    _doses.add(dose);
    await _commit();
  }
}

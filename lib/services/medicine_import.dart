import 'dart:convert';

import '../models/medicine.dart';

/// お薬手帳の QR コードや写真から読み取った薬。書かれていなかった項目は null。
class ImportedMedicine {
  const ImportedMedicine({
    required this.name,
    this.doseLabel,
    this.usage,
    this.hospital,
    this.maxPer24h,
    this.intervalMinutes,
  });

  final String name;
  final String? doseLabel;
  final String? usage;
  final String? hospital;
  final int? maxPer24h;
  final int? intervalMinutes;

  /// AI の応答 (JSON 配列) を読む。名前の無い要素や範囲外の数値は採用しない。
  static List<ImportedMedicine> parseList(String text) {
    String? string(Object? v) =>
        v is String && v.trim().isNotEmpty ? v.trim() : null;
    int? number(Object? v, int max) =>
        v is num && v == v.truncate() && v >= 1 && v <= max ? v.toInt() : null;

    final json = jsonDecode(text);
    if (json is! List) throw const FormatException('JSON array expected');
    return [
      for (final m in json)
        if (m is Map && string(m['name']) != null)
          ImportedMedicine(
            name: string(m['name'])!,
            doseLabel: string(m['dosePerTime']),
            usage: string(m['usage']),
            hospital: string(m['hospital']),
            maxPer24h: number(m['timesPerDay'], 99),
            intervalMinutes: number(m['minIntervalMinutes'], 999 * 60 + 59),
          ),
    ];
  }

  /// 登録済みの薬と違う項目。読み取れなかった項目は違いとして扱わない。
  Set<MedicineField> changesFrom(Medicine m) => {
    // 全角・半角などの表記揺れだけなら変更とみなさない
    if (normalizeMedicineName(name) != normalizeMedicineName(m.name))
      MedicineField.name,
    if (doseLabel != null && doseLabel != m.doseLabel) MedicineField.dose,
    if (usage != null && usage != m.usage) MedicineField.usage,
    if (hospital != null &&
        normalizeMedicineName(hospital!) != normalizeMedicineName(m.hospital))
      MedicineField.hospital,
    if (intervalMinutes != null && intervalMinutes != m.intervalMinutes)
      MedicineField.interval,
    if (maxPer24h != null && maxPer24h != m.maxPer24h) MedicineField.max,
  };

  /// [approved] の項目だけを [m] に上書きする。
  Medicine applyTo(Medicine m, Set<MedicineField> approved) {
    T? pick<T>(MedicineField f, T? value) =>
        approved.contains(f) ? value : null;
    return m.copyWith(
      name: pick(MedicineField.name, name),
      doseLabel: pick(MedicineField.dose, doseLabel),
      usage: pick(MedicineField.usage, usage),
      hospital: pick(MedicineField.hospital, hospital),
      intervalMinutes: pick(MedicineField.interval, intervalMinutes),
      maxPer24h: pick(MedicineField.max, maxPer24h),
    );
  }
}

enum MedicineField { name, dose, usage, hospital, interval, max }

/// 全角・半角、大文字・小文字、空白の違いを無視して比べるための名前。
///
/// 規格（60mg など）が違えば別の薬なので、それ以外の表記揺れは寄せない。
String normalizeMedicineName(String name) => toFullWidthKana(
  toHalfWidthAscii(name),
).toLowerCase().replaceAll(RegExp(r'\s'), '');

/// 全角の英数字と記号を半角にする。
String toHalfWidthAscii(String text) => String.fromCharCodes([
  for (final c in text.runes)
    // 全角英数記号 (！〜～) は半角と同じ並びで 0xFEE0 ずれている
    if (c >= 0xFF01 && c <= 0xFF5E) c - 0xFEE0 else c,
]);

/// 半角カタカナを全角にする。濁点・半濁点は前の文字と1文字にまとめる。
String toFullWidthKana(String text) {
  // U+FF61 (｡) から U+FF9F (ﾟ) までに対応する全角文字
  const full =
      '。「」、・ヲァィゥェォャュョッーアイウエオカキクケコサシスセソタチツテトナニヌネノハヒフヘホマミムメモヤユヨラリルレロワン゛゜';
  const voiced = {
    'ウ': 'ヴ', 'カ': 'ガ', 'キ': 'ギ', 'ク': 'グ', 'ケ': 'ゲ', 'コ': 'ゴ', //
    'サ': 'ザ', 'シ': 'ジ', 'ス': 'ズ', 'セ': 'ゼ', 'ソ': 'ゾ',
    'タ': 'ダ', 'チ': 'ヂ', 'ツ': 'ヅ', 'テ': 'デ', 'ト': 'ド',
    'ハ': 'バ', 'ヒ': 'ビ', 'フ': 'ブ', 'ヘ': 'ベ', 'ホ': 'ボ',
  };
  const semiVoiced = {'ハ': 'パ', 'ヒ': 'ピ', 'フ': 'プ', 'ヘ': 'ペ', 'ホ': 'ポ'};
  final out = <String>[];
  for (final c in text.runes) {
    final marks = c == 0xFF9E ? voiced : (c == 0xFF9F ? semiVoiced : null);
    final combined = out.isEmpty ? null : marks?[out.last];
    if (combined != null) {
      out.last = combined;
    } else {
      out.add(
        c >= 0xFF61 && c <= 0xFF9F ? full[c - 0xFF61] : String.fromCharCode(c),
      );
    }
  }
  return out.join();
}

/// 同じ名前で登録済みの薬。無ければ null。
Medicine? findDuplicate(ImportedMedicine imported, List<Medicine> medicines) {
  final name = normalizeMedicineName(imported.name);
  for (final m in medicines) {
    if (normalizeMedicineName(m.name) == name) return m;
  }
  return null;
}

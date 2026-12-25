import 'cp932.dart';
import 'medicine_import.dart';
import 'qr_reader.dart';

/// 読んだ QR コードを取り込んだ結果。
enum ScanResult {
  /// お薬手帳の QR コードではない。
  notNotebook,

  /// 続きの QR コードがまだある。
  partial,

  /// すべて揃った。
  complete,
}

/// お薬手帳の QR コードを、分割されていても1つにまとめて読む。
///
/// 形式は「JAHIS 電子版お薬手帳データフォーマット仕様書 Ver.2.5」による。
/// 分割には、QR 自体の連結機能と、データ側の分割制御レコード (911) の2種類があり、
/// 両方が同時に使われることもある。
class NotebookQrCollector {
  final _symbols = <(String id, int total), Map<int, List<int>>>{};
  final _parts = <String, Map<int, List<String>>>{};

  /// 直近に読んだコードが属する組の、読み取り済みの数と全体の数。
  (int, int) progress = (0, 0);

  /// 揃ったときの、薬の一覧。
  List<ImportedMedicine> medicines = const [];

  ScanResult add(QrSymbol symbol) {
    if (symbol.total == 1) return _addData(symbol.bytes);

    // 先頭のコードを読めば、お薬手帳かどうかが分かる
    if (symbol.index == 0 && !_isNotebook(symbol.bytes)) {
      return ScanResult.notNotebook;
    }
    final key = (symbol.id, symbol.total);
    final group = _symbols.putIfAbsent(key, () => {});
    final previous = group[symbol.index];
    if (previous != null && !_equals(previous, symbol.bytes)) {
      // 別の明細書のコードがたまたま同じ番号だった。混ぜずに読み直す
      group.clear();
    }
    group[symbol.index] = symbol.bytes;
    progress = (group.length, symbol.total);
    if (group.length < symbol.total) return ScanResult.partial;
    return _addData([for (var i = 0; i < symbol.total; i++) ...group[i]!]);
  }

  ScanResult _addData(List<int> bytes) {
    if (!_isNotebook(bytes)) return ScanResult.notNotebook;
    final lines = decodeCp932(bytes).split(RegExp(r'[\r\n\x1a]+'));
    final control = lines.map(_fields).where((f) => f[0] == '911').firstOrNull;
    final body = [
      for (final line in lines.skip(1))
        if (line.isNotEmpty && _fields(line)[0] != '911') line,
    ];

    final total = control == null ? 1 : int.tryParse(_at(control, 2)) ?? 1;
    if (total <= 1) {
      medicines = parseNotebook(body);
      return ScanResult.complete;
    }
    final number = int.tryParse(_at(control!, 3));
    if (number == null || number < 1 || number > total) {
      return ScanResult.notNotebook;
    }
    final parts = _parts.putIfAbsent('${control[1]}/$total', () => {});
    parts[number] = body;
    progress = (parts.length, total);
    if (parts.length < total) return ScanResult.partial;
    medicines = parseNotebook([for (var i = 1; i <= total; i++) ...parts[i]!]);
    return ScanResult.complete;
  }

  static bool _isNotebook(List<int> bytes) =>
      String.fromCharCodes(bytes.take(7)) == 'JAHISTC';

  static bool _equals(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
}

List<String> _fields(String line) =>
    line.split(',').map((s) => s.trim()).toList();

String _at(List<String> fields, int i) => i < fields.length ? fields[i] : '';

/// お薬手帳のレコードから薬を取り出す。患者や医師の氏名などは読まずに捨てる。
List<ImportedMedicine> parseNotebook(List<String> lines) {
  final found = <_Drug>[];
  // RP 番号（処方の番号）は、調剤日 (レコード 5) が変わると振り直される
  var group = <String, _Prescription>{};
  var hospital = '';
  var department = '';
  for (final f in lines.map(_fields)) {
    final rp = group.putIfAbsent(_at(f, 1), _Prescription.new);
    switch (f[0]) {
      case '5':
        group = {};
        hospital = department = '';
      // 調剤した所。点数表コードが医科 (1) か歯科 (3) なら、薬局ではなく
      // 院内処方をした病院。薬局のデータでは続く 51 に病院名が入る
      case '11' when const {'1', '3'}.contains(_at(f, 3)):
        hospital = _at(f, 1);
      case '51' when _at(f, 1).isNotEmpty:
        hospital = _at(f, 1);
      // 次の 55 が現れるまでの薬は、この医師の処方。氏名は使わず診療科だけ読む
      case '55':
        department = _at(f, 2);
      case '201' when _at(f, 2).isNotEmpty:
        final drug = _Drug(
          rp,
          _at(f, 2),
          _at(f, 3) + _at(f, 4),
          [hospital, department].where((s) => s.isNotEmpty).join(' '),
        );
        rp.last = drug;
        found.add(drug);
      case '281':
        rp.last?.notes.add(_at(f, 2));
      case '301':
        rp.usage = _at(f, 2).replaceAll(RegExp('^【|】\$'), '');
        rp.form = _at(f, 5);
      case '311':
        rp.notes.add(_at(f, 2));
    }
  }
  return [
    for (final d in found)
      // 9 は注射針などの材料
      if (d.rp.form != '9')
        ImportedMedicine(
          name: toFullWidthKana(d.name),
          doseLabel: d.rp.form == '3' ? d.amount : null,
          usage: _usage(d),
          hospital: d.hospital.isEmpty ? null : toFullWidthKana(d.hospital),
          maxPer24h: timesPerDay(d.rp.usage),
        ),
  ];
}

class _Prescription {
  String usage = '';
  String form = '';
  final notes = <String>[];
  _Drug? last;
}

class _Drug {
  _Drug(this.rp, this.name, this.amount, this.hospital);

  final _Prescription rp;
  final String name;

  /// 用量。剤形によって意味が違い、内服は1日量、屯服は1回量、外用などは全量。
  final String amount;
  final String hospital;
  final notes = <String>[];
}

String? _usage(_Drug d) {
  final daily = const {'1', '6', '7'}.contains(d.rp.form);
  final text = [
    // 1日量を1回量と取り違えないよう、明記して用法に入れる。
    // 朝夕で量が違うこともあるため、回数で割って1回量にすることはしない
    if (daily && d.amount.isNotEmpty) '1日量 ${d.amount}',
    d.rp.usage,
    ...d.notes,
    ...d.rp.notes,
  ].where((s) => s.isNotEmpty).join(' ・ ');
  return text.isEmpty ? null : toFullWidthKana(text);
}

/// 用法に「分3」「1日3回」と明記された1日の回数。「1日3〜4回」のような幅は読まない。
int? timesPerDay(String usage) {
  final half = toHalfWidthAscii(usage).replaceAll(' ', '');
  final match = RegExp(
    r'(?<!\d)(?:分(\d{1,2})(?![\d~〜\-・.])|1日(\d{1,2})回)',
  ).firstMatch(half);
  final n = int.tryParse(match?.group(1) ?? match?.group(2) ?? '');
  return n == null || n < 1 ? null : n;
}

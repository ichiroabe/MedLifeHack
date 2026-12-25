import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:medlifehack/models/medicine.dart';
import 'package:medlifehack/services/cp932.dart';
import 'package:medlifehack/services/cp932_table.dart';
import 'package:medlifehack/services/medicine_import.dart';
import 'package:medlifehack/services/notebook_qr.dart';
import 'package:medlifehack/services/qr_reader.dart';

// JAHIS 電子版お薬手帳データフォーマット仕様書 Ver.2.5 の出力例を基にした架空のデータ
const head = [
  'JAHISTC08,1',
  '1,鈴木 太郎,1,19580303,,,,,,,',
  '5,R020410,1',
  '11,株式会社 工業会薬局 駅前店,13,4,1234567,,,,1',
  '51,医療法人 工業会病院,13,1,1234567,1',
  '55,工業会 次郎,内科,1',
];
const body = [
  '201,1,ｺﾘｵﾊﾟﾝｶﾌﾟｾﾙ5mg,6,Ｃ,2,620004992,1,,,',
  '281,1,朝：３Ｃ、昼：２Ｃ、夕：１Ｃ,1',
  '201,1,ﾌｪﾛﾍﾞﾘﾝ配合錠,6,錠,2,620425801,1,,,',
  '301,1,【分３ 毎食後服用】,5,日分,1,1,,1',
  '311,1,一包化,1',
  '201,2,テスト頓服錠６０ｍｇ,1,錠,1,,1,,,',
  '301,2,疼痛時 １日３回まで,10,回分,3,1,,1',
  '201,3,ｲｿｼﾞﾝｶﾞｰｸﾞﾙ液7%,60,ml,2,620008969,1,,,',
  '301,3,【１日３～４回 うがい】,1,調剤,5,1,,1',
  '201,4,ﾍﾟﾝﾆｰﾄﾞﾙ30G/8mm(ﾉﾎﾞ),60,本,2,710010093,1,,,',
  '301,4,,1,調剤,9,1,,1',
];

/// 文字を CP932 にする。アプリでは使わないのでテストにだけ置く。
final _codes = <int, List<int>>{
  for (var c = 0; c < 0x80; c++) c: [c],
  for (var c = 0xA1; c <= 0xDF; c++) 0xFF61 + c - 0xA1: [c],
  for (final (row, chars) in cp932Table.indexed)
    for (var i = 0; i < chars.length; i++)
      chars.codeUnitAt(i): [
        row < 31 ? 0x81 + row : 0xE0 + row - 31,
        i < 63 ? 0x40 + i : 0x41 + i,
      ],
};

List<int> encode(List<String> lines) => [
  for (final c in lines.map((l) => '$l\r\n').join().codeUnits) ..._codes[c]!,
];

void main() {
  void expectMedicines(List<ImportedMedicine> m) {
    // 材料（注射針）は含めない
    expect(m.map((m) => m.name), [
      'コリオパンカプセル5mg',
      'フェロベリン配合錠',
      'テスト頓服錠６０ｍｇ',
      'イソジンガーグル液7%',
    ]);
    // 内服の用量は1日量なので、1回量には入れない
    expect(m[0].doseLabel, isNull);
    expect(m[0].usage, '1日量 6Ｃ ・ 分３ 毎食後服用 ・ 朝：３Ｃ、昼：２Ｃ、夕：１Ｃ ・ 一包化');
    expect(m[0].maxPer24h, 3);
    expect(m[1].usage, '1日量 6錠 ・ 分３ 毎食後服用 ・ 一包化');
    // 屯服の用量は1回量
    expect(m[2].doseLabel, '1錠');
    expect(m[2].maxPer24h, 3);
    // 外用の用量は全量。回数に幅があれば上限を決めない
    expect(m[3].doseLabel, isNull);
    expect(m[3].usage, '１日３～４回 うがい');
    expect(m[3].maxPer24h, isNull);
    // 処方元は病院と診療科。薬局や医師の名前は入れない
    expect(m.map((m) => m.hospital).toSet(), {'医療法人 工業会病院 内科'});
    // 仕様に投与間隔の項目は無い
    expect(m.every((m) => m.intervalMinutes == null), isTrue);
  }

  test('1個の QR コードから薬を読む', () {
    final c = NotebookQrCollector();
    expect(c.add(QrSymbol(encode([...head, ...body]))), ScanResult.complete);
    expectMedicines(c.medicines);
  });

  test('処方元は調剤ごと・医師ごとに読み、院内処方なら調剤した病院にする', () {
    final m = parseNotebook([
      '5,R020410,1',
      '11,工業会薬局,13,4,1234567,,,,1',
      '51,Ａ病院,13,1,1234567,1',
      '55,工業会 次郎,内科,1',
      '201,1,薬1,1,錠,1,,1',
      '55,佐藤 三郎,皮膚科,1',
      '201,2,薬2,1,錠,1,,1',
      '5,R020301,1',
      '11,Ｂ医院,13,1,7654321,,,,1',
      '201,1,薬3,1,錠,1,,1',
      '5,R020201,1',
      '11,工業会薬局,13,4,1234567,,,,1',
      '201,1,薬4,1,錠,1,,1',
    ]);
    expect(m.map((m) => m.hospital), ['Ａ病院 内科', 'Ａ病院 皮膚科', 'Ｂ医院', null]);
  });

  test('連結された QR コードは、順不同でも、漢字の途中で切れていても読める', () {
    final data = encode([...head, ...body]);
    // どこで切れても読めるよう、すべての位置で2つに分けて確かめる
    for (var cut = 7; cut < data.length; cut++) {
      final c = NotebookQrCollector();
      final first = QrSymbol(data.sublist(0, cut), total: 2, id: '9');
      final second = QrSymbol(data.sublist(cut), index: 1, total: 2, id: '9');
      expect(c.add(second), ScanResult.partial);
      expect(c.add(second), ScanResult.partial); // 同じものを映し続けた場合
      expect(c.progress, (1, 2));
      expect(c.add(first), ScanResult.complete);
      expectMedicines(c.medicines);
    }
  });

  test('データ側で分割された QR コードをまとめて読む', () {
    // RP 番号1の薬と用法が、別のデータに分かれている
    final c = NotebookQrCollector();
    expect(
      c.add(
        QrSymbol(encode([head[0], ...body.skip(3), '911,12345678901234,2,2'])),
      ),
      ScanResult.partial,
    );
    expect(c.progress, (1, 2));
    expect(
      c.add(
        QrSymbol(encode([...head, ...body.take(3), '911,12345678901234,2,1'])),
      ),
      ScanResult.complete,
    );
    expectMedicines(c.medicines);
  });

  test('番号が偶然同じ別の明細書とは混ぜない', () {
    final c = NotebookQrCollector();
    QrSymbol part(int i, String s) =>
        QrSymbol(ascii.encode(s), index: i, total: 2, id: '7');
    c.add(part(0, 'JAHISTC08,1\r\n201,1,OLD,'));
    expect(c.add(part(0, 'JAHISTC08,1\r\n201,1,NEW,')), ScanResult.partial);
    expect(c.add(part(1, '1,T,1,,1\r\n')), ScanResult.complete);
    expect(c.medicines.single.name, 'NEW');
  });

  test('お薬手帳以外の QR コードは断る', () {
    expect(
      NotebookQrCollector().add(QrSymbol(ascii.encode('https://example.com/'))),
      ScanResult.notNotebook,
    );
  });

  test('変換できない文字があっても、ほかの部分は読める', () {
    final bytes = [
      ...ascii.encode('JAHISTC08,1\r\n201,1,A'),
      ...[0xF0, 0x40], // 外字
      ...ascii.encode('B,1,T,1,,1\r\n'),
    ];
    final c = NotebookQrCollector();
    expect(c.add(QrSymbol(bytes)), ScanResult.complete);
    expect(c.medicines.single.name, 'A■B');
  });

  test('Shift_JIS を文字にする', () {
    expect(
      decodeCp932([
        ...[0x31, 0x81, 0x60, 0x87, 0x54, 0x87, 0x72, 0xB1, 0xFA, 0x5C], //
        ...[0x83, 0x5C], // 2バイト目が「\\」と同じ文字
      ]),
      '1～Ⅰ㎎ｱ纊ソ',
    );
    expect(decodeCp932([0x41, 0x83]), 'A■'); // 途中で切れている
  });

  test('1日の回数は、明記されている場合だけ読む', () {
    expect(timesPerDay('分２ 朝夕食後服用'), 2);
    expect(timesPerDay('1日1回 就寝前'), 1);
    expect(timesPerDay('毎食後服用'), isNull);
    expect(timesPerDay('1日3～4回 うがい'), isNull);
    expect(timesPerDay('1日3〜4回 うがい'), isNull);
    expect(timesPerDay('食前30分 服用'), isNull);
    expect(timesPerDay('食後30分3錠'), isNull);
  });

  test('半角カナで書かれた同じ薬を重複とみなす', () {
    const registered = Medicine(id: 'a', name: 'コリオパンカプセル５ｍｇ');
    expect(
      findDuplicate(const ImportedMedicine(name: 'ｺﾘｵﾊﾟﾝｶﾌﾟｾﾙ5mg'), [
        registered,
      ]),
      registered,
    );
  });
}

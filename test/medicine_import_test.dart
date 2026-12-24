import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:medlifehack/models/medicine.dart';
import 'package:medlifehack/services/gemini_service.dart';
import 'package:medlifehack/services/medicine_import.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const registered = Medicine(
    id: 'a',
    name: 'テスト錠60mg',
    intervalMinutes: 360,
    maxPer24h: 3,
    doseLabel: '1錠',
  );

  test('応答の不正な値は採用しない', () {
    final list = ImportedMedicine.parseList(
      '[{"name":" A ","dosePerTime":"","timesPerDay":0,"minIntervalMinutes":-5},'
      '{"name":null},{"name":"B","timesPerDay":3,"minIntervalMinutes":360}]',
    );
    expect(list, hasLength(2));
    expect(list[0].name, 'A');
    expect(list[0].doseLabel, isNull);
    expect(list[0].maxPer24h, isNull);
    expect(list[0].intervalMinutes, isNull);
    expect(list[1].maxPer24h, 3);
    expect(list[1].intervalMinutes, 360);
  });

  test('全角・半角の違いは同じ薬、規格違いは別の薬とみなす', () {
    ImportedMedicine named(String n) => ImportedMedicine(name: n);
    expect(findDuplicate(named('テスト錠 ６０ｍｇ'), [registered]), registered);
    expect(findDuplicate(named('テスト錠100mg'), [registered]), isNull);
  });

  test('違う項目だけを挙げ、承認した項目だけ上書きする', () {
    const photo = ImportedMedicine(
      name: 'テスト錠６０ｍｇ',
      doseLabel: '2錠',
      maxPer24h: 2,
    );
    // 読み取れなかった間隔と用法は変更扱いにしない
    expect(photo.changesFrom(registered), {
      MedicineField.dose,
      MedicineField.max,
    });
    final result = photo.applyTo(registered, {MedicineField.dose});
    expect(result.id, 'a');
    expect(result.doseLabel, '2錠');
    expect(result.maxPer24h, 3);
    expect(result.intervalMinutes, 360);
  });

  group('GeminiService', () {
    final image = (bytes: Uint8List.fromList([1, 2]), mimeType: 'image/jpeg');

    Future<GeminiService> service(
      Object body, {
      int status = 200,
      void Function(http.Request)? onRequest,
    }) async {
      SharedPreferences.setMockInitialValues({});
      FlutterSecureStorage.setMockInitialValues({});
      final s = GeminiService(
        client: MockClient((r) async {
          onRequest?.call(r);
          return http.Response.bytes(utf8.encode(jsonEncode(body)), status);
        }),
      );
      await s.setApiKey('secret');
      return s;
    }

    Object answer(String text, {String reason = 'STOP'}) => {
      'candidates': [
        {
          'finishReason': reason,
          'content': {
            'parts': [
              {'text': '考え中', 'thought': true},
              {'text': text},
            ],
          },
        },
      ],
    };

    test('写真を送って薬を受け取る。キーは URL に含めない', () async {
      late http.Request sent;
      final s = await service(
        answer('[{"name":"テスト錠"}]'),
        onRequest: (r) => sent = r,
      );
      final list = await s.readMedicines([image]);
      expect(list.single.name, 'テスト錠');
      expect(sent.url.toString(), isNot(contains('secret')));
      expect(sent.headers['x-goog-api-key'], 'secret');
      final parts = jsonDecode(sent.body)['contents'][0]['parts'] as List;
      expect(parts.first['inlineData']['data'], base64Encode([1, 2]));
    });

    test('途中で切れた応答は使わない', () async {
      final s = await service(answer('[]', reason: 'MAX_TOKENS'));
      expect(s.readMedicines([image]), throwsA(isA<GeminiException>()));
    });

    test('API のエラー理由を伝える', () async {
      final s = await service({
        'error': {'message': 'API key not valid'},
      }, status: 400);
      expect(
        s.readMedicines([image]),
        throwsA(predicate((e) => '$e' == 'HTTP 400: API key not valid')),
      );
    });
  });
}

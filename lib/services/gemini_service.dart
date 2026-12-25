import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'medicine_import.dart';

/// Gemini API の呼び出しと、その設定（APIキー・モデル名）の保管。
class GeminiService {
  GeminiService({http.Client? client}) : _client = client ?? http.Client();

  static const defaultModel = 'gemini-3.8-flash';
  static const _apiKeyKey = 'gemini_api_key';
  static const _modelKey = 'gemini_model';
  static const _host = 'generativelanguage.googleapis.com';

  // 応答が返らないまま待ち続けないように必ず打ち切る
  static const _listTimeout = Duration(seconds: 20);
  static const _generateTimeout = Duration(seconds: 120);

  final http.Client _client;
  final _secure = const FlutterSecureStorage();

  Future<String> getApiKey() async {
    try {
      return await _secure.read(key: _apiKeyKey) ?? '';
    } catch (_) {
      // 機種変更の復元などで復号できない場合は未登録として扱い、入れ直してもらう
      return '';
    }
  }

  Future<void> setApiKey(String key) => key.isEmpty
      ? _secure.delete(key: _apiKeyKey)
      : _secure.write(key: _apiKeyKey, value: key);

  Future<String> getModel() async {
    final saved = (await SharedPreferences.getInstance()).getString(_modelKey);
    return saved == null || saved.isEmpty ? defaultModel : saved;
  }

  Future<void> setModel(String model) async =>
      (await SharedPreferences.getInstance()).setString(_modelKey, model);

  // キーは URL に付けるとエラー表示などに混ざり得るため、ヘッダーで送る
  Map<String, String> _headers(String key) => {
    'x-goog-api-key': key,
    'Content-Type': 'application/json',
  };

  /// APIキーで使えるモデルのうち、文章を生成できるものの一覧。
  Future<List<String>> listModels(String apiKey) async {
    final names = <String>[];
    String? token;
    // トークンが尽きるまで辿る（暴走防止に5ページで打ち切り）
    for (var page = 0; page < 5; page++) {
      final response = await _client
          .get(
            Uri.https(_host, '/v1beta/models', {
              'pageSize': '100',
              'pageToken': ?token,
            }),
            headers: _headers(apiKey),
          )
          .timeout(_listTimeout);
      final json = _decode(response);
      for (final m in (json['models'] as List? ?? const [])) {
        final methods = m['supportedGenerationMethods'] as List? ?? const [];
        final name = (m['name'] as String).replaceFirst('models/', '');
        // 画像生成・音声などの専用モデルは読み取りに使えないので名前で除く
        final special = RegExp('image|tts|embedding|aqa|audio|live|robotics');
        if (methods.contains('generateContent') && !special.hasMatch(name)) {
          names.add(name);
        }
      }
      token = json['nextPageToken'] as String?;
      if (token == null || token.isEmpty) break;
    }
    return names..sort();
  }

  static const _prompt = '''
画像は日本のお薬手帳、または薬の説明書・薬袋です。写っている薬をすべて抜き出してください。

- 画像に書かれている内容だけを使い、推測や薬の一般知識で補わないこと。書かれていない項目、読み取れない項目は null にする。
- 患者名、生年月日、医師名、薬局名などは出力しない。
- 同じ薬が複数回載っている場合は、日付が最も新しいものだけにする。

name: 薬の名前。規格（例: 60mg）も含めて書かれているとおりに。
dosePerTime: 1回の量（例: 1錠）。1日量しか書かれていなければ null。
usage: 用法の記載（例: 1日3回 毎食後）。
hospital: その薬を処方した病院・医院の名前。診療科も書かれていれば「○○病院 内科」のように続ける。薬局名しか書かれていなければ null。
timesPerDay: 1日の回数。「1日3回」「1日3回まで」なら 3。書かれていなければ null。
minIntervalMinutes: 「6時間以上あけて」のように投与間隔が明記されている場合だけ、分に直した値。1日の回数から計算してはいけない。''';

  static Map<String, dynamic> _field(String type) => {
    'type': type,
    'nullable': true,
  };

  static final _schema = {
    'type': 'ARRAY',
    'items': {
      'type': 'OBJECT',
      'properties': {
        'name': {'type': 'STRING'},
        'dosePerTime': _field('STRING'),
        'usage': _field('STRING'),
        'hospital': _field('STRING'),
        'timesPerDay': _field('INTEGER'),
        'minIntervalMinutes': _field('INTEGER'),
      },
      'required': ['name'],
    },
  };

  /// お薬手帳の写真（JPEG など）から薬を読み取る。
  Future<List<ImportedMedicine>> readMedicines(
    List<({Uint8List bytes, String mimeType})> images,
  ) async {
    final response = await _client
        .post(
          Uri.https(
            _host,
            '/v1beta/models/${await getModel()}:generateContent',
          ),
          headers: _headers(await getApiKey()),
          body: jsonEncode({
            'contents': [
              {
                'role': 'user',
                'parts': [
                  for (final i in images)
                    {
                      'inlineData': {
                        'mimeType': i.mimeType,
                        'data': base64Encode(i.bytes),
                      },
                    },
                  {'text': _prompt},
                ],
              },
            ],
            'generationConfig': {
              'responseMimeType': 'application/json',
              'responseSchema': _schema,
            },
          }),
        )
        .timeout(_generateTimeout);

    final candidates = _decode(response)['candidates'] as List? ?? const [];
    final candidate = candidates.isEmpty ? null : candidates.first as Map;
    final reason = candidate?['finishReason'];
    // 途中で切れた応答を使うと薬が抜け落ちるため、正常終了だけ受け付ける
    if (reason != 'STOP') {
      throw GeminiException('Gemini: ${reason ?? 'empty response'}');
    }
    final parts = candidate!['content']?['parts'] as List? ?? const [];
    final text = [
      for (final p in parts)
        if (p['thought'] != true) p['text'] as String? ?? '',
    ].join();
    return ImportedMedicine.parseList(text);
  }

  /// 本文を UTF-8 の JSON として読む。エラー応答なら理由付きで投げる。
  Map<String, dynamic> _decode(http.Response response) {
    Object? json;
    try {
      json = jsonDecode(utf8.decode(response.bodyBytes));
    } on FormatException {
      // JSON でないエラー本文は下で HTTP の番号だけ伝える
    }
    if (response.statusCode == 200 && json is Map<String, dynamic>) return json;
    final error = json is Map ? json['error'] : null;
    final message = error is Map ? error['message'] : null;
    throw GeminiException(
      'HTTP ${response.statusCode}${message == null ? '' : ': $message'}',
    );
  }
}

class GeminiException implements Exception {
  GeminiException(this.message);

  final String message;

  @override
  String toString() => message;
}

import 'package:flutter/services.dart';

/// QR コード1個分の中身。
///
/// お薬手帳の QR は Shift_JIS で、文字の途中で次のコードに分かれることがある。
/// そのため、すべて揃うまで文字にはせず、バイト列のまま扱う。
class QrSymbol {
  const QrSymbol(this.bytes, {this.index = 0, this.total = 1, this.id = ''});

  final List<int> bytes;

  /// 連結コード（最大16個で1つのデータ）での位置と個数。単独なら 0 と 1。
  final int index;
  final int total;

  /// 同じデータの連結コード同士で一致する値。
  final String id;
}

/// 画像から QR コードを探す。処理は端末の中だけで行う (MainActivity.kt)。
class QrReader {
  static const _channel = MethodChannel('medlifehack/qr');

  /// [luminance] は明るさだけの画像（1画素1バイト）。見つからなければ null。
  Future<QrSymbol?> read(Uint8List luminance, int width, int height) async {
    final r = await _channel.invokeMapMethod<String, Object?>('read', {
      'pixels': luminance,
      'width': width,
      'height': height,
    });
    if (r == null) return null;
    final total = r['total']! as int;
    return QrSymbol(
      r['bytes']! as Uint8List,
      // 連結コードでなければ -1 が入っている
      index: total > 1 ? r['index']! as int : 0,
      total: total > 1 ? total : 1,
      id: r['id'] as String? ?? '',
    );
  }
}

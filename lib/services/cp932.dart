import 'cp932_table.dart';

/// Windows の Shift_JIS (CP932) のバイト列を文字にする。
///
/// 変換できない文字は、お薬手帳の仕様書での外字の扱いに倣い「■」にする。
String decodeCp932(List<int> bytes) {
  final out = StringBuffer();
  for (var i = 0; i < bytes.length; i++) {
    final b = bytes[i];
    if (b < 0x80) {
      out.writeCharCode(b);
    } else if (b >= 0xA1 && b <= 0xDF) {
      out.writeCharCode(0xFF61 + b - 0xA1); // 半角カタカナ
    } else if (b == 0x80 || b == 0xA0 || b > 0xFC || i + 1 == bytes.length) {
      out.write('■');
    } else {
      final trail = bytes[i + 1];
      if (trail < 0x40 || trail == 0x7F || trail > 0xFC) {
        out.write('■'); // 2バイト目ではないので、次の文字として読み直す
      } else {
        final row = b <= 0x9F ? b - 0x81 : b - 0xE0 + 31;
        out.write(cp932Table[row][trail - (trail < 0x7F ? 0x40 : 0x41)]);
        i++;
      }
    }
  }
  return out.toString();
}

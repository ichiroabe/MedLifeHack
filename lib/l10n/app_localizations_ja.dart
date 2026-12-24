// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get navRecord => '記録';

  @override
  String get navHistory => '履歴';

  @override
  String get navStats => 'グラフ';

  @override
  String get addMedicine => '薬を追加';

  @override
  String get editMedicine => '薬を編集';

  @override
  String get emptyMedicines => 'まず、記録したい薬を追加してください';

  @override
  String get emptyHistory => '投与の記録はまだありません';

  @override
  String get statusOk => '投与OK';

  @override
  String get statusNg => '投与NG';

  @override
  String remaining(String time) {
    return 'あと $time';
  }

  @override
  String nextAt(String time) {
    return '$time から投与できます';
  }

  @override
  String get elapsedLabel => '前回から';

  @override
  String get lastDoseLabel => '前回の投与';

  @override
  String get noDoseYet => 'まだ記録がありません';

  @override
  String get count24hLabel => '直近24時間';

  @override
  String count24h(int count) {
    return '$count回';
  }

  @override
  String count24hMax(int count, int max) {
    return '$count / $max回';
  }

  @override
  String get reasonLimit => '24時間の上限回数に達しています';

  @override
  String intervalInfo(String time) {
    return '$time以上あける';
  }

  @override
  String get takeNow => '今、投与した';

  @override
  String get takeAt => '時刻を指定して記録';

  @override
  String recorded(String name, String time) {
    return '$name を $time に記録しました';
  }

  @override
  String get undo => '取り消す';

  @override
  String get cancel => 'キャンセル';

  @override
  String get save => '保存';

  @override
  String get delete => '削除';

  @override
  String get ngConfirmTitle => 'まだ投与の時間ではありません';

  @override
  String ngConfirmBody(String name, String time, String remaining) {
    return '$name は $time まで投与NGです（あと $remaining）。それでも投与を記録しますか？';
  }

  @override
  String get recordAnyway => 'それでも記録';

  @override
  String get futureError => '未来の時刻は記録できません';

  @override
  String get fieldName => '薬の名前';

  @override
  String get fieldDose => '1回の量（任意）';

  @override
  String get fieldDoseHint => '例: 1錠';

  @override
  String get fieldIntervalHours => '間隔（時間）';

  @override
  String get fieldIntervalMinutes => '分';

  @override
  String get fieldMax => '24時間の上限回数（任意）';

  @override
  String get errName => '名前を入力してください';

  @override
  String get errInterval => '1分以上にしてください';

  @override
  String get errMinutes => '0〜59';

  @override
  String get errMax => '1以上の数字にしてください';

  @override
  String get disclaimer =>
      'OK / NG は設定した間隔と上限回数による目安です。用法・用量は医師や薬剤師の指示、添付文書に従ってください。';

  @override
  String deleteMedicineTitle(String name) {
    return '$name を削除しますか？';
  }

  @override
  String deleteMedicineBody(int count) {
    return 'この薬の投与記録 $count件もすべて削除されます。元に戻せません。';
  }

  @override
  String get doseDeleted => '記録を削除しました';

  @override
  String get editTime => '時刻を変更';

  @override
  String get periodDay => '日';

  @override
  String get periodWeek => '週';

  @override
  String get periodMonth => '月';

  @override
  String get previousPeriod => '前の期間';

  @override
  String get nextPeriod => '次の期間';

  @override
  String get allMedicines => 'すべての薬';

  @override
  String get totalDoses => '投与回数';

  @override
  String get peakHour => '多い時間帯';

  @override
  String timesCount(int count) {
    return '$count回';
  }

  @override
  String hourRange(int from) {
    return '$from時台';
  }

  @override
  String get chartByDay => '日ごとの投与回数';

  @override
  String get chartByHour => '時間帯ごとの投与回数';

  @override
  String get noData => 'この期間の記録はありません';

  @override
  String get showTable => '表で見る';

  @override
  String durDays(int d, int h) {
    return '$d日$h時間';
  }

  @override
  String durHours(int h, int m) {
    return '$h時間$m分';
  }

  @override
  String durHoursOnly(int h) {
    return '$h時間';
  }

  @override
  String durMinutes(int m) {
    return '$m分';
  }
}

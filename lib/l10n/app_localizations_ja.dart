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
  String get undo => '取り消す';

  @override
  String get cancel => 'キャンセル';

  @override
  String get save => '保存';

  @override
  String get delete => '削除';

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

  @override
  String get settings => '設定';

  @override
  String get addManually => '手で入力';

  @override
  String get importFromPhoto => 'お薬手帳から取り込む';

  @override
  String get fieldUsage => '用法（任意）';

  @override
  String get fieldUsageHint => '例: 1日3回 毎食後';

  @override
  String get aiSettings => 'AI（Gemini）';

  @override
  String get aiSettingsBody => 'お薬手帳の写真の読み取りと、薬の概要の取り込みに使います。使わない場合は設定不要です。';

  @override
  String get apiKey => 'Gemini API キー';

  @override
  String get apiKeyHelp =>
      'Google AI Studio（aistudio.google.com）で取得できます。この端末内に暗号化して保存します。空にして保存すると削除されます。';

  @override
  String get showKey => 'キーを表示';

  @override
  String get hideKey => 'キーを隠す';

  @override
  String get model => 'モデル名';

  @override
  String get fetchModels => '使えるモデルの一覧から選ぶ';

  @override
  String get settingsSaved => '設定を保存しました';

  @override
  String get noApiKey => '先に設定画面で Gemini API キーを登録してください';

  @override
  String get openSettings => '設定を開く';

  @override
  String get importPrivacy =>
      '写真は Google の Gemini API に送信されます。無料枠では、送った内容が Google の製品改善に使われ、人が確認することがあります。Google は無料枠に個人情報や機微な情報を送らないよう求めているため、有料枠の API キーをおすすめします。氏名・生年月日などは写さないでください。';

  @override
  String get takePhoto => '撮影';

  @override
  String get pickPhotos => '写真を選ぶ';

  @override
  String get removePhoto => '写真を外す';

  @override
  String get analyze => '送信して読み取る';

  @override
  String get analyzing => '読み取っています…';

  @override
  String get importFailed => '読み取れませんでした';

  @override
  String get cannotPick => '写真を取得できませんでした';

  @override
  String get noMedicineFound =>
      '写真から薬を見つけられませんでした。明るい場所で、文字がはっきり写るように撮り直してください。';

  @override
  String get reviewNote => 'AI の読み取りは間違うことがあります。必ずお薬手帳の実物と見比べてください。';

  @override
  String get importTarget => '取り込み先';

  @override
  String get targetNew => '新しい薬として追加';

  @override
  String targetExisting(String name) {
    return '登録済み: $name';
  }

  @override
  String get approveChanges => '上書きする項目にチェックしてください';

  @override
  String get noChanges => '登録内容と同じです。変更はありません。';

  @override
  String currentValue(String value) {
    return '今: $value';
  }

  @override
  String newValue(String value) {
    return '取り込み: $value';
  }

  @override
  String get notSet => '未設定';

  @override
  String get labelName => '薬の名前';

  @override
  String get labelDose => '1回の量';

  @override
  String get labelUsage => '用法';

  @override
  String get labelInterval => '間隔';

  @override
  String get labelMax => '24時間の上限回数';

  @override
  String get intervalMissing => 'お薬手帳に投与間隔の記載がありません。医師や薬剤師の指示を確認して入力してください。';

  @override
  String get applyImport => '取り込む';

  @override
  String get nothingSelected => '取り込む項目が選ばれていません';

  @override
  String imported(int added, int updated) {
    return '追加 $added件、更新 $updated件';
  }

  @override
  String get importCamera => 'お薬手帳をカメラで撮影';

  @override
  String get importGallery => 'お薬手帳の写真を選ぶ';

  @override
  String get trackMedicine => '投与OK / NGを判定する';

  @override
  String get trackMedicineBody => '前回の投与からの時間で判定します。投与間隔の入力が必要です。';

  @override
  String get importUntrackedNote =>
      '新しい薬は「判定なし」で登録されます。取り込んだあとに「薬」タブで、グループに入れたり、投与OK / NGの判定を始めたりできます。';

  @override
  String get importQr => 'お薬手帳のQRコードを読み取る';

  @override
  String get qrHint => '薬局の明細書やお薬手帳のQRコードを、1つずつ枠に入れてください';

  @override
  String qrProgress(int read, int total) {
    return '$total個のうち$read個を読み取りました。続きのQRコードを映してください';
  }

  @override
  String get qrNotNotebook => 'お薬手帳のQRコードではありません';

  @override
  String get qrNoMedicine => 'このQRコードには薬の情報がありません';

  @override
  String get cameraDenied => 'カメラを使えません。スマホの設定で MedLifeHack にカメラを許可してください。';

  @override
  String get retry => 'もう一度';

  @override
  String get reviewNoteQr => 'お薬手帳の実物と見比べて確認してください。QRコードの情報は、この端末の中だけで処理しています。';

  @override
  String get reviewTitle => '取り込む薬の確認';

  @override
  String get addGroup => 'グループを作る';

  @override
  String get editGroup => 'グループを編集';

  @override
  String get groupName => 'グループの名前';

  @override
  String get groupPresets => '起床時,朝食後,昼食後,夕食後,就寝前';

  @override
  String get groupMedicines => 'まとめて記録する薬';

  @override
  String get groupNote =>
      '1つの薬を複数のグループに入れられます。「判定なし」の薬も記録できますが、投与OK / NGは表示しません。';

  @override
  String get errGroupEmpty => '薬を1つ以上選んでください';

  @override
  String get deleteGroupBody => '薬と投与記録は残ります。';

  @override
  String get notEvaluated => '判定なし';

  @override
  String takeGroupNow(int count) {
    return '$count件すべて、今、投与した';
  }

  @override
  String groupRecorded(String name, int count, String time) {
    return '$name（$count件）を $time に記録しました';
  }

  @override
  String get groupNgTitle => 'まだ投与の時間ではない薬があります';

  @override
  String get recordExceptNg => 'NGの薬を除いて記録';

  @override
  String get recordAll => 'NGの薬も含めて記録';

  @override
  String get navMedicines => '薬';

  @override
  String get groups => 'グループ';

  @override
  String get groupsBody => '「記録」タブには、ここで作ったグループが並びます。1つの薬だけのグループも作れます。';

  @override
  String get medicinesBody => 'スイッチを入れた薬は、投与OK / NGを判定します（投与間隔の入力が必要です）。';

  @override
  String get noGroup => 'グループなし（記録タブに出ません）';

  @override
  String get homeNoMedicine => '「薬」タブで薬を登録し、グループを作ると、ここで投与を記録できます';

  @override
  String get homeNoGroup => '投与はグループごとに記録します。「薬」タブで「朝食後」などのグループを作ってください';

  @override
  String get openMedicines => '「薬」タブを開く';

  @override
  String get ungrouped => 'グループに入っていないため、記録できない薬があります';

  @override
  String get fieldHospital => '処方元の病院（任意）';

  @override
  String get fieldHospitalHint => '例: ○○病院 内科';

  @override
  String get labelHospital => '処方元の病院';

  @override
  String prescribedBy(String name) {
    return '処方: $name';
  }

  @override
  String get fieldSummary => '薬の概要（任意）';

  @override
  String get askSummary => '薬の名前からAIで概要を取り込む';

  @override
  String get summaryAsking => '調べています…';

  @override
  String get summaryPrivacy => '薬の名前だけを Google の Gemini API に送ります。';

  @override
  String get summaryNote => 'AIの内容は間違うことがあります。正確な情報は、添付文書や薬剤師に確認してください。';

  @override
  String get summaryOverwrite => '今の概要は上書きされます。';

  @override
  String get summaryByAi => '【AIによる概要】';

  @override
  String get summaryCautions => '■ 注意点';

  @override
  String get summarySideEffects => '■ 主な副作用';

  @override
  String summaryUnknown(String name) {
    return '「$name」の概要は分かりませんでした。薬の名前が正しいか確認してください。';
  }

  @override
  String get summaryFailed => '概要を取り込めませんでした';

  @override
  String get aiLanguage => '日本語';

  @override
  String get appearance => '画面の明るさ';

  @override
  String get themeSystem => '自動';

  @override
  String get themeLight => '通常';

  @override
  String get themeDark => 'ダーク';

  @override
  String get appearanceBody => '「自動」では、スマホ本体の設定に合わせます。';
}

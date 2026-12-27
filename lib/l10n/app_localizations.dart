import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ja.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ja'),
  ];

  /// No description provided for @navRecord.
  ///
  /// In ja, this message translates to:
  /// **'記録'**
  String get navRecord;

  /// No description provided for @navHistory.
  ///
  /// In ja, this message translates to:
  /// **'履歴'**
  String get navHistory;

  /// No description provided for @navStats.
  ///
  /// In ja, this message translates to:
  /// **'グラフ'**
  String get navStats;

  /// No description provided for @addMedicine.
  ///
  /// In ja, this message translates to:
  /// **'薬を追加'**
  String get addMedicine;

  /// No description provided for @editMedicine.
  ///
  /// In ja, this message translates to:
  /// **'薬を編集'**
  String get editMedicine;

  /// No description provided for @emptyMedicines.
  ///
  /// In ja, this message translates to:
  /// **'まず、記録したい薬を追加してください'**
  String get emptyMedicines;

  /// No description provided for @emptyHistory.
  ///
  /// In ja, this message translates to:
  /// **'投与の記録はまだありません'**
  String get emptyHistory;

  /// No description provided for @statusOk.
  ///
  /// In ja, this message translates to:
  /// **'投与OK'**
  String get statusOk;

  /// No description provided for @statusNg.
  ///
  /// In ja, this message translates to:
  /// **'投与NG'**
  String get statusNg;

  /// No description provided for @remaining.
  ///
  /// In ja, this message translates to:
  /// **'あと {time}'**
  String remaining(String time);

  /// No description provided for @nextAt.
  ///
  /// In ja, this message translates to:
  /// **'{time} から投与できます'**
  String nextAt(String time);

  /// No description provided for @elapsedLabel.
  ///
  /// In ja, this message translates to:
  /// **'前回から'**
  String get elapsedLabel;

  /// No description provided for @lastDoseLabel.
  ///
  /// In ja, this message translates to:
  /// **'前回の投与'**
  String get lastDoseLabel;

  /// No description provided for @noDoseYet.
  ///
  /// In ja, this message translates to:
  /// **'まだ記録がありません'**
  String get noDoseYet;

  /// No description provided for @count24hLabel.
  ///
  /// In ja, this message translates to:
  /// **'直近24時間'**
  String get count24hLabel;

  /// No description provided for @count24h.
  ///
  /// In ja, this message translates to:
  /// **'{count}回'**
  String count24h(int count);

  /// No description provided for @count24hMax.
  ///
  /// In ja, this message translates to:
  /// **'{count} / {max}回'**
  String count24hMax(int count, int max);

  /// No description provided for @reasonLimit.
  ///
  /// In ja, this message translates to:
  /// **'24時間の上限回数に達しています'**
  String get reasonLimit;

  /// No description provided for @intervalInfo.
  ///
  /// In ja, this message translates to:
  /// **'{time}以上あける'**
  String intervalInfo(String time);

  /// No description provided for @takeNow.
  ///
  /// In ja, this message translates to:
  /// **'今、投与した'**
  String get takeNow;

  /// No description provided for @takeAt.
  ///
  /// In ja, this message translates to:
  /// **'時刻を指定して記録'**
  String get takeAt;

  /// No description provided for @undo.
  ///
  /// In ja, this message translates to:
  /// **'取り消す'**
  String get undo;

  /// No description provided for @cancel.
  ///
  /// In ja, this message translates to:
  /// **'キャンセル'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In ja, this message translates to:
  /// **'保存'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In ja, this message translates to:
  /// **'削除'**
  String get delete;

  /// No description provided for @recordAnyway.
  ///
  /// In ja, this message translates to:
  /// **'それでも記録'**
  String get recordAnyway;

  /// No description provided for @futureError.
  ///
  /// In ja, this message translates to:
  /// **'未来の時刻は記録できません'**
  String get futureError;

  /// No description provided for @fieldName.
  ///
  /// In ja, this message translates to:
  /// **'薬の名前'**
  String get fieldName;

  /// No description provided for @fieldDose.
  ///
  /// In ja, this message translates to:
  /// **'1回の量（任意）'**
  String get fieldDose;

  /// No description provided for @fieldDoseHint.
  ///
  /// In ja, this message translates to:
  /// **'例: 1錠'**
  String get fieldDoseHint;

  /// No description provided for @fieldIntervalHours.
  ///
  /// In ja, this message translates to:
  /// **'間隔（時間）'**
  String get fieldIntervalHours;

  /// No description provided for @fieldIntervalMinutes.
  ///
  /// In ja, this message translates to:
  /// **'分'**
  String get fieldIntervalMinutes;

  /// No description provided for @fieldMax.
  ///
  /// In ja, this message translates to:
  /// **'24時間の上限回数（任意）'**
  String get fieldMax;

  /// No description provided for @errName.
  ///
  /// In ja, this message translates to:
  /// **'名前を入力してください'**
  String get errName;

  /// No description provided for @errInterval.
  ///
  /// In ja, this message translates to:
  /// **'1分以上にしてください'**
  String get errInterval;

  /// No description provided for @errMinutes.
  ///
  /// In ja, this message translates to:
  /// **'0〜59'**
  String get errMinutes;

  /// No description provided for @errMax.
  ///
  /// In ja, this message translates to:
  /// **'1以上の数字にしてください'**
  String get errMax;

  /// No description provided for @disclaimer.
  ///
  /// In ja, this message translates to:
  /// **'OK / NG は設定した間隔と上限回数による目安です。用法・用量は医師や薬剤師の指示、添付文書に従ってください。'**
  String get disclaimer;

  /// No description provided for @deleteMedicineTitle.
  ///
  /// In ja, this message translates to:
  /// **'{name} を削除しますか？'**
  String deleteMedicineTitle(String name);

  /// No description provided for @deleteMedicineBody.
  ///
  /// In ja, this message translates to:
  /// **'この薬の投与記録 {count}件もすべて削除されます。元に戻せません。'**
  String deleteMedicineBody(int count);

  /// No description provided for @doseDeleted.
  ///
  /// In ja, this message translates to:
  /// **'記録を削除しました'**
  String get doseDeleted;

  /// No description provided for @editTime.
  ///
  /// In ja, this message translates to:
  /// **'時刻を変更'**
  String get editTime;

  /// No description provided for @periodDay.
  ///
  /// In ja, this message translates to:
  /// **'日'**
  String get periodDay;

  /// No description provided for @periodWeek.
  ///
  /// In ja, this message translates to:
  /// **'週'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In ja, this message translates to:
  /// **'月'**
  String get periodMonth;

  /// No description provided for @previousPeriod.
  ///
  /// In ja, this message translates to:
  /// **'前の期間'**
  String get previousPeriod;

  /// No description provided for @nextPeriod.
  ///
  /// In ja, this message translates to:
  /// **'次の期間'**
  String get nextPeriod;

  /// No description provided for @allMedicines.
  ///
  /// In ja, this message translates to:
  /// **'すべての薬'**
  String get allMedicines;

  /// No description provided for @totalDoses.
  ///
  /// In ja, this message translates to:
  /// **'投与回数'**
  String get totalDoses;

  /// No description provided for @peakHour.
  ///
  /// In ja, this message translates to:
  /// **'多い時間帯'**
  String get peakHour;

  /// No description provided for @timesCount.
  ///
  /// In ja, this message translates to:
  /// **'{count}回'**
  String timesCount(int count);

  /// No description provided for @hourRange.
  ///
  /// In ja, this message translates to:
  /// **'{from}時台'**
  String hourRange(int from);

  /// No description provided for @chartByDay.
  ///
  /// In ja, this message translates to:
  /// **'日ごとの投与回数'**
  String get chartByDay;

  /// No description provided for @chartByHour.
  ///
  /// In ja, this message translates to:
  /// **'時間帯ごとの投与回数'**
  String get chartByHour;

  /// No description provided for @noData.
  ///
  /// In ja, this message translates to:
  /// **'この期間の記録はありません'**
  String get noData;

  /// No description provided for @showTable.
  ///
  /// In ja, this message translates to:
  /// **'表で見る'**
  String get showTable;

  /// No description provided for @durDays.
  ///
  /// In ja, this message translates to:
  /// **'{d}日{h}時間'**
  String durDays(int d, int h);

  /// No description provided for @durHours.
  ///
  /// In ja, this message translates to:
  /// **'{h}時間{m}分'**
  String durHours(int h, int m);

  /// No description provided for @durHoursOnly.
  ///
  /// In ja, this message translates to:
  /// **'{h}時間'**
  String durHoursOnly(int h);

  /// No description provided for @durMinutes.
  ///
  /// In ja, this message translates to:
  /// **'{m}分'**
  String durMinutes(int m);

  /// No description provided for @settings.
  ///
  /// In ja, this message translates to:
  /// **'設定'**
  String get settings;

  /// No description provided for @addManually.
  ///
  /// In ja, this message translates to:
  /// **'手で入力'**
  String get addManually;

  /// No description provided for @importFromPhoto.
  ///
  /// In ja, this message translates to:
  /// **'お薬手帳から取り込む'**
  String get importFromPhoto;

  /// No description provided for @fieldUsage.
  ///
  /// In ja, this message translates to:
  /// **'用法（任意）'**
  String get fieldUsage;

  /// No description provided for @fieldUsageHint.
  ///
  /// In ja, this message translates to:
  /// **'例: 1日3回 毎食後'**
  String get fieldUsageHint;

  /// No description provided for @aiSettings.
  ///
  /// In ja, this message translates to:
  /// **'AI（Gemini）'**
  String get aiSettings;

  /// No description provided for @aiSettingsBody.
  ///
  /// In ja, this message translates to:
  /// **'お薬手帳の写真の読み取りと、薬の概要の取り込みに使います。使わない場合は設定不要です。'**
  String get aiSettingsBody;

  /// No description provided for @apiKey.
  ///
  /// In ja, this message translates to:
  /// **'Gemini API キー'**
  String get apiKey;

  /// No description provided for @apiKeyHelp.
  ///
  /// In ja, this message translates to:
  /// **'Google AI Studio（aistudio.google.com）で取得できます。この端末内に暗号化して保存します。空にして保存すると削除されます。'**
  String get apiKeyHelp;

  /// No description provided for @showKey.
  ///
  /// In ja, this message translates to:
  /// **'キーを表示'**
  String get showKey;

  /// No description provided for @hideKey.
  ///
  /// In ja, this message translates to:
  /// **'キーを隠す'**
  String get hideKey;

  /// No description provided for @model.
  ///
  /// In ja, this message translates to:
  /// **'モデル名'**
  String get model;

  /// No description provided for @fetchModels.
  ///
  /// In ja, this message translates to:
  /// **'使えるモデルの一覧から選ぶ'**
  String get fetchModels;

  /// No description provided for @settingsSaved.
  ///
  /// In ja, this message translates to:
  /// **'設定を保存しました'**
  String get settingsSaved;

  /// No description provided for @noApiKey.
  ///
  /// In ja, this message translates to:
  /// **'先に設定画面で Gemini API キーを登録してください'**
  String get noApiKey;

  /// No description provided for @openSettings.
  ///
  /// In ja, this message translates to:
  /// **'設定を開く'**
  String get openSettings;

  /// No description provided for @importPrivacy.
  ///
  /// In ja, this message translates to:
  /// **'写真は Google の Gemini API に送信されます。無料枠では、送った内容が Google の製品改善に使われ、人が確認することがあります。Google は無料枠に個人情報や機微な情報を送らないよう求めているため、有料枠の API キーをおすすめします。氏名・生年月日などは写さないでください。'**
  String get importPrivacy;

  /// No description provided for @takePhoto.
  ///
  /// In ja, this message translates to:
  /// **'撮影'**
  String get takePhoto;

  /// No description provided for @pickPhotos.
  ///
  /// In ja, this message translates to:
  /// **'写真を選ぶ'**
  String get pickPhotos;

  /// No description provided for @removePhoto.
  ///
  /// In ja, this message translates to:
  /// **'写真を外す'**
  String get removePhoto;

  /// No description provided for @analyze.
  ///
  /// In ja, this message translates to:
  /// **'送信して読み取る'**
  String get analyze;

  /// No description provided for @analyzing.
  ///
  /// In ja, this message translates to:
  /// **'読み取っています…'**
  String get analyzing;

  /// No description provided for @importFailed.
  ///
  /// In ja, this message translates to:
  /// **'読み取れませんでした'**
  String get importFailed;

  /// No description provided for @cannotPick.
  ///
  /// In ja, this message translates to:
  /// **'写真を取得できませんでした'**
  String get cannotPick;

  /// No description provided for @noMedicineFound.
  ///
  /// In ja, this message translates to:
  /// **'写真から薬を見つけられませんでした。明るい場所で、文字がはっきり写るように撮り直してください。'**
  String get noMedicineFound;

  /// No description provided for @reviewNote.
  ///
  /// In ja, this message translates to:
  /// **'AI の読み取りは間違うことがあります。必ずお薬手帳の実物と見比べてください。'**
  String get reviewNote;

  /// No description provided for @importTarget.
  ///
  /// In ja, this message translates to:
  /// **'取り込み先'**
  String get importTarget;

  /// No description provided for @targetNew.
  ///
  /// In ja, this message translates to:
  /// **'新しい薬として追加'**
  String get targetNew;

  /// No description provided for @targetExisting.
  ///
  /// In ja, this message translates to:
  /// **'登録済み: {name}'**
  String targetExisting(String name);

  /// No description provided for @approveChanges.
  ///
  /// In ja, this message translates to:
  /// **'上書きする項目にチェックしてください'**
  String get approveChanges;

  /// No description provided for @noChanges.
  ///
  /// In ja, this message translates to:
  /// **'登録内容と同じです。変更はありません。'**
  String get noChanges;

  /// No description provided for @currentValue.
  ///
  /// In ja, this message translates to:
  /// **'今: {value}'**
  String currentValue(String value);

  /// No description provided for @newValue.
  ///
  /// In ja, this message translates to:
  /// **'取り込み: {value}'**
  String newValue(String value);

  /// No description provided for @notSet.
  ///
  /// In ja, this message translates to:
  /// **'未設定'**
  String get notSet;

  /// No description provided for @labelName.
  ///
  /// In ja, this message translates to:
  /// **'薬の名前'**
  String get labelName;

  /// No description provided for @labelDose.
  ///
  /// In ja, this message translates to:
  /// **'1回の量'**
  String get labelDose;

  /// No description provided for @labelUsage.
  ///
  /// In ja, this message translates to:
  /// **'用法'**
  String get labelUsage;

  /// No description provided for @labelInterval.
  ///
  /// In ja, this message translates to:
  /// **'間隔'**
  String get labelInterval;

  /// No description provided for @labelMax.
  ///
  /// In ja, this message translates to:
  /// **'24時間の上限回数'**
  String get labelMax;

  /// No description provided for @intervalMissing.
  ///
  /// In ja, this message translates to:
  /// **'お薬手帳に投与間隔の記載がありません。医師や薬剤師の指示を確認して入力してください。'**
  String get intervalMissing;

  /// No description provided for @applyImport.
  ///
  /// In ja, this message translates to:
  /// **'取り込む'**
  String get applyImport;

  /// No description provided for @nothingSelected.
  ///
  /// In ja, this message translates to:
  /// **'取り込む項目が選ばれていません'**
  String get nothingSelected;

  /// No description provided for @imported.
  ///
  /// In ja, this message translates to:
  /// **'追加 {added}件、更新 {updated}件'**
  String imported(int added, int updated);

  /// No description provided for @importCamera.
  ///
  /// In ja, this message translates to:
  /// **'お薬手帳をカメラで撮影'**
  String get importCamera;

  /// No description provided for @importGallery.
  ///
  /// In ja, this message translates to:
  /// **'お薬手帳の写真を選ぶ'**
  String get importGallery;

  /// No description provided for @trackMedicine.
  ///
  /// In ja, this message translates to:
  /// **'投与OK / NGを判定する'**
  String get trackMedicine;

  /// No description provided for @trackMedicineBody.
  ///
  /// In ja, this message translates to:
  /// **'前回の投与からの時間で判定します。投与間隔の入力が必要です。'**
  String get trackMedicineBody;

  /// No description provided for @importUntrackedNote.
  ///
  /// In ja, this message translates to:
  /// **'新しい薬は「判定なし」で登録されます。取り込んだあとに「薬」タブで、グループに入れたり、投与OK / NGの判定を始めたりできます。'**
  String get importUntrackedNote;

  /// No description provided for @importQr.
  ///
  /// In ja, this message translates to:
  /// **'お薬手帳のQRコードを読み取る'**
  String get importQr;

  /// No description provided for @qrHint.
  ///
  /// In ja, this message translates to:
  /// **'薬局の明細書やお薬手帳のQRコードを、1つずつ枠に入れてください'**
  String get qrHint;

  /// No description provided for @qrProgress.
  ///
  /// In ja, this message translates to:
  /// **'{total}個のうち{read}個を読み取りました。続きのQRコードを映してください'**
  String qrProgress(int read, int total);

  /// No description provided for @qrNotNotebook.
  ///
  /// In ja, this message translates to:
  /// **'お薬手帳のQRコードではありません'**
  String get qrNotNotebook;

  /// No description provided for @qrNoMedicine.
  ///
  /// In ja, this message translates to:
  /// **'このQRコードには薬の情報がありません'**
  String get qrNoMedicine;

  /// No description provided for @cameraDenied.
  ///
  /// In ja, this message translates to:
  /// **'カメラを使えません。スマホの設定で MedLifeHack にカメラを許可してください。'**
  String get cameraDenied;

  /// No description provided for @retry.
  ///
  /// In ja, this message translates to:
  /// **'もう一度'**
  String get retry;

  /// No description provided for @reviewNoteQr.
  ///
  /// In ja, this message translates to:
  /// **'お薬手帳の実物と見比べて確認してください。QRコードの情報は、この端末の中だけで処理しています。'**
  String get reviewNoteQr;

  /// No description provided for @reviewTitle.
  ///
  /// In ja, this message translates to:
  /// **'取り込む薬の確認'**
  String get reviewTitle;

  /// No description provided for @addGroup.
  ///
  /// In ja, this message translates to:
  /// **'グループを作る'**
  String get addGroup;

  /// No description provided for @editGroup.
  ///
  /// In ja, this message translates to:
  /// **'グループを編集'**
  String get editGroup;

  /// No description provided for @groupName.
  ///
  /// In ja, this message translates to:
  /// **'グループの名前'**
  String get groupName;

  /// No description provided for @groupPresets.
  ///
  /// In ja, this message translates to:
  /// **'起床時,朝食後,昼食後,夕食後,就寝前'**
  String get groupPresets;

  /// No description provided for @groupMedicines.
  ///
  /// In ja, this message translates to:
  /// **'まとめて記録する薬'**
  String get groupMedicines;

  /// No description provided for @groupNote.
  ///
  /// In ja, this message translates to:
  /// **'1つの薬を複数のグループに入れられます。「判定なし」の薬も記録できますが、投与OK / NGは表示しません。'**
  String get groupNote;

  /// No description provided for @errGroupEmpty.
  ///
  /// In ja, this message translates to:
  /// **'薬を1つ以上選んでください'**
  String get errGroupEmpty;

  /// No description provided for @deleteGroupBody.
  ///
  /// In ja, this message translates to:
  /// **'薬と投与記録は残ります。'**
  String get deleteGroupBody;

  /// No description provided for @notEvaluated.
  ///
  /// In ja, this message translates to:
  /// **'判定なし'**
  String get notEvaluated;

  /// No description provided for @takeGroupNow.
  ///
  /// In ja, this message translates to:
  /// **'{count}件すべて、今、投与した'**
  String takeGroupNow(int count);

  /// No description provided for @groupRecorded.
  ///
  /// In ja, this message translates to:
  /// **'{name}（{count}件）を {time} に記録しました'**
  String groupRecorded(String name, int count, String time);

  /// No description provided for @groupNgTitle.
  ///
  /// In ja, this message translates to:
  /// **'まだ投与の時間ではない薬があります'**
  String get groupNgTitle;

  /// No description provided for @recordExceptNg.
  ///
  /// In ja, this message translates to:
  /// **'NGの薬を除いて記録'**
  String get recordExceptNg;

  /// No description provided for @recordAll.
  ///
  /// In ja, this message translates to:
  /// **'NGの薬も含めて記録'**
  String get recordAll;

  /// No description provided for @navMedicines.
  ///
  /// In ja, this message translates to:
  /// **'薬'**
  String get navMedicines;

  /// No description provided for @groups.
  ///
  /// In ja, this message translates to:
  /// **'グループ'**
  String get groups;

  /// No description provided for @groupsBody.
  ///
  /// In ja, this message translates to:
  /// **'「記録」タブには、ここで作ったグループが並びます。1つの薬だけのグループも作れます。'**
  String get groupsBody;

  /// No description provided for @medicinesBody.
  ///
  /// In ja, this message translates to:
  /// **'スイッチを入れた薬は、投与OK / NGを判定します（投与間隔の入力が必要です）。'**
  String get medicinesBody;

  /// No description provided for @noGroup.
  ///
  /// In ja, this message translates to:
  /// **'グループなし（記録タブに出ません）'**
  String get noGroup;

  /// No description provided for @homeNoMedicine.
  ///
  /// In ja, this message translates to:
  /// **'「薬」タブで薬を登録し、グループを作ると、ここで投与を記録できます'**
  String get homeNoMedicine;

  /// No description provided for @homeNoGroup.
  ///
  /// In ja, this message translates to:
  /// **'投与はグループごとに記録します。「薬」タブで「朝食後」などのグループを作ってください'**
  String get homeNoGroup;

  /// No description provided for @openMedicines.
  ///
  /// In ja, this message translates to:
  /// **'「薬」タブを開く'**
  String get openMedicines;

  /// No description provided for @ungrouped.
  ///
  /// In ja, this message translates to:
  /// **'グループに入っていないため、記録できない薬があります'**
  String get ungrouped;

  /// No description provided for @fieldHospital.
  ///
  /// In ja, this message translates to:
  /// **'処方元の病院（任意）'**
  String get fieldHospital;

  /// No description provided for @fieldHospitalHint.
  ///
  /// In ja, this message translates to:
  /// **'例: ○○病院 内科'**
  String get fieldHospitalHint;

  /// No description provided for @labelHospital.
  ///
  /// In ja, this message translates to:
  /// **'処方元の病院'**
  String get labelHospital;

  /// No description provided for @prescribedBy.
  ///
  /// In ja, this message translates to:
  /// **'処方: {name}'**
  String prescribedBy(String name);

  /// No description provided for @fieldSummary.
  ///
  /// In ja, this message translates to:
  /// **'薬の概要（任意）'**
  String get fieldSummary;

  /// No description provided for @askSummary.
  ///
  /// In ja, this message translates to:
  /// **'薬の名前からAIで概要を取り込む'**
  String get askSummary;

  /// No description provided for @summaryAsking.
  ///
  /// In ja, this message translates to:
  /// **'調べています…'**
  String get summaryAsking;

  /// No description provided for @summaryPrivacy.
  ///
  /// In ja, this message translates to:
  /// **'薬の名前だけを Google の Gemini API に送ります。'**
  String get summaryPrivacy;

  /// No description provided for @summaryNote.
  ///
  /// In ja, this message translates to:
  /// **'AIの内容は間違うことがあります。正確な情報は、添付文書や薬剤師に確認してください。'**
  String get summaryNote;

  /// No description provided for @summaryOverwrite.
  ///
  /// In ja, this message translates to:
  /// **'今の概要は上書きされます。'**
  String get summaryOverwrite;

  /// No description provided for @summaryByAi.
  ///
  /// In ja, this message translates to:
  /// **'【AIによる概要】'**
  String get summaryByAi;

  /// No description provided for @summaryCautions.
  ///
  /// In ja, this message translates to:
  /// **'■ 注意点'**
  String get summaryCautions;

  /// No description provided for @summarySideEffects.
  ///
  /// In ja, this message translates to:
  /// **'■ 主な副作用'**
  String get summarySideEffects;

  /// No description provided for @summaryUnknown.
  ///
  /// In ja, this message translates to:
  /// **'「{name}」の概要は分かりませんでした。薬の名前が正しいか確認してください。'**
  String summaryUnknown(String name);

  /// No description provided for @summaryFailed.
  ///
  /// In ja, this message translates to:
  /// **'概要を取り込めませんでした'**
  String get summaryFailed;

  /// No description provided for @aiLanguage.
  ///
  /// In ja, this message translates to:
  /// **'日本語'**
  String get aiLanguage;

  /// No description provided for @appearance.
  ///
  /// In ja, this message translates to:
  /// **'画面の明るさ'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In ja, this message translates to:
  /// **'自動'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In ja, this message translates to:
  /// **'通常'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In ja, this message translates to:
  /// **'ダーク'**
  String get themeDark;

  /// No description provided for @appearanceBody.
  ///
  /// In ja, this message translates to:
  /// **'「自動」では、スマホ本体の設定に合わせます。'**
  String get appearanceBody;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ja'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ja':
      return AppLocalizationsJa();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}

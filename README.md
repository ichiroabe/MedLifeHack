# MedLifeHack

薬を投与した時刻を記録し、前回からの経過時間をもとに、次の投与が **OK / NG** か、NG なら **あと何時間何分か** を表示する Android アプリです。

> OK / NG は、設定した間隔と上限回数による目安です。用法・用量は医師や薬剤師の指示、添付文書に従ってください。

## 機能

- **記録**: 薬ごとに投与 OK / NG、残り時間、前回からの経過時間、直近24時間の回数を表示。ワンタップで記録（取り消し可）。過去の時刻を指定した記録も可能
- **判定**: 「投与間隔」と「24時間の上限回数（任意）」の両方を満たしたときだけ OK。NG のときに記録しようとすると確認を出す
- **履歴**: 記録の一覧、時刻の修正、削除
- **グラフ**: 日 / 週 / 月単位の投与回数と時間帯。薬ごとの絞り込み
- **お薬手帳から取り込み**: カメラで撮影するか写真を選ぶと、Gemini で薬の名前・量・用法などを読み取り、確認してから登録。登録済みの薬は、違う項目のうち承認したものだけを上書き
- 日本語 / 英語、ダークモード対応

薬と投与記録は端末内にだけ保存します。通信するのは、写真の取り込みと、設定画面でのモデル一覧の取得のときだけです。

### 写真の取り込み（Gemini）

設定画面で、Google AI Studio で取得した API キーを登録すると使えます。キーは Android Keystore を使って暗号化し、端末内に保存します。

写真は Google の Gemini API に送信されます。無料枠では送信内容が製品改善に使われ、人が確認することがあります。Google は無料枠に個人情報や機微な情報を送らないよう求めているため、有料枠のキーを推奨します（[利用規約](https://ai.google.dev/gemini-api/terms)）。

## 開発

Flutter 3.44.6（Dart 3.12.2）/ Java 17。

```bash
flutter pub get
```

```bash
flutter test
```

```bash
flutter run
```

文言は `lib/l10n/app_ja.arb` と `app_en.arb` にあり、変更後は `flutter gen-l10n` を実行します。

## CI とリリース

`.github/workflows/build.yml` は ManidocMobile と同じ構成です。`main` への push で APK をビルドし、`pubspec.yaml` の `version` に対応する `v` タグがまだ無ければ、タグと Release を作って APK を添付します。

次の Repository secrets の登録が必要です。未登録だとビルドは失敗します。

| Secret | 内容 |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | リリース用キーストアを base64 化したもの |
| `ANDROID_KEYSTORE_PASSWORD` | キーストアのパスワード |
| `ANDROID_KEY_ALIAS` | 鍵のエイリアス |
| `ANDROID_KEY_PASSWORD` | 鍵のパスワード |

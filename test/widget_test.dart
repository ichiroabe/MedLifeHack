import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:medlifehack/main.dart';
import 'package:medlifehack/models/dose_group.dart';
import 'package:medlifehack/models/medicine.dart';
import 'package:medlifehack/screens/import_review_screen.dart';
import 'package:medlifehack/services/gemini_service.dart';
import 'package:medlifehack/services/med_store.dart';
import 'package:medlifehack/services/medicine_import.dart';
import 'package:medlifehack/services/theme_setting.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late SharedPreferences prefs;
  late MedStore store;

  Future<void> start(
    WidgetTester tester, {
    Map<String, Object> saved = const {},
    GeminiService? gemini,
  }) async {
    tester.platformDispatcher.localesTestValue = const [Locale('ja')];
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.platformDispatcher.clearAllTestValues);
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues(saved);
    FlutterSecureStorage.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    store = MedStore(prefs);
    await tester.pumpWidget(
      MedLifeHackApp(
        store: store,
        gemini: gemini ?? GeminiService(),
        theme: ThemeSetting(prefs),
      ),
    );
  }

  const med = Medicine(id: 'm', name: 'テスト薬', intervalMinutes: 360);
  const group = DoseGroup(id: 'g', name: '頓服', medicineIds: ['m']);

  /// 下のバーでタブを切り替える。
  Future<void> tab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('薬を追加して投与を記録すると NG になり、再起動後も残る', (tester) async {
    await start(tester);
    await tester.tap(find.text('「薬」タブを開く'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('薬を追加'));
    await tester.pumpAndSettle();

    // 名前と間隔が無いと保存できない
    await tester.tap(find.text('保存'));
    await tester.pump();
    expect(find.text('名前を入力してください'), findsOneWidget);
    expect(find.text('1分以上にしてください'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, '薬の名前'), 'テスト薬');
    await tester.enterText(find.widgetWithText(TextFormField, '間隔（時間）'), '6');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    // グループに入れるまでは記録できない
    await tab(tester, '記録');
    expect(find.textContaining('グループを作ってください'), findsOneWidget);
    await store.saveGroup(
      DoseGroup(id: 'g', name: '頓服', medicineIds: [store.medicines.single.id]),
    );
    await tester.pumpAndSettle();
    expect(find.text('投与OK'), findsOneWidget);
    // 記録の画面に編集の入口は無い
    expect(find.byIcon(Icons.edit_outlined), findsNothing);

    await tester.tap(find.text('今、投与した'));
    await tester.pumpAndSettle();
    expect(find.text('投与NG  あと 6時間'), findsOneWidget);

    final reloaded = MedStore(prefs);
    expect(reloaded.medicines.single.name, 'テスト薬');
    expect(reloaded.doses, hasLength(1));
  });

  testWidgets('NG のときは確認し、キャンセルなら記録しない', (tester) async {
    await start(tester);
    await store.saveMedicine(med);
    await store.saveGroup(group);
    store.recordDose('m', DateTime.now().subtract(const Duration(hours: 1)));
    await tester.pump();

    await tester.tap(find.text('今、投与した'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('キャンセル'));
    await tester.pumpAndSettle();
    expect(store.doses, hasLength(1));

    await tester.tap(find.text('今、投与した'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('それでも記録'));
    await tester.pumpAndSettle();
    expect(store.doses, hasLength(2));

    await tester.tap(find.text('取り消す'));
    await tester.pumpAndSettle();
    expect(store.doses, hasLength(1));
  });

  testWidgets('履歴の削除は取り消せる', (tester) async {
    await start(tester);
    await store.saveMedicine(med);
    store.recordDose('m', DateTime.now());
    await tester.tap(find.text('履歴'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('削除'));
    await tester.pumpAndSettle();
    expect(find.text('投与の記録はまだありません'), findsOneWidget);
    await tester.tap(find.text('取り消す'));
    await tester.pumpAndSettle();
    expect(find.text('テスト薬'), findsOneWidget);
  });

  testWidgets('グラフを日・週・月で切り替えられる', (tester) async {
    await start(tester);
    await store.saveMedicine(med);
    store.recordDose('m', DateTime.now());
    await tester.tap(find.text('グラフ'));
    await tester.pumpAndSettle();
    expect(find.text('日ごとの投与回数'), findsOneWidget);
    expect(find.text('時間帯ごとの投与回数'), findsOneWidget);
    await tester.tap(find.text('日'));
    await tester.pumpAndSettle();
    expect(find.text('日ごとの投与回数'), findsNothing);
    expect(find.text('時間帯ごとの投与回数'), findsOneWidget);
    await tester.tap(find.text('月'));
    await tester.pumpAndSettle();
    expect(find.text('日ごとの投与回数'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('壊れた保存データは上書きで失わないよう退避する', (tester) async {
    await start(tester, saved: {'medlifehack.data.v1': '{broken'});
    expect(store.medicines, isEmpty);
    expect(prefs.getString('medlifehack.data.broken'), '{broken');
  });

  testWidgets('APIキーが無ければ設定へ案内し、登録すると取り込みに進める', (tester) async {
    await start(tester);
    await tab(tester, '薬');
    await tester.tap(find.text('お薬手帳をカメラで撮影'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('設定を開く'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextField, 'Gemini API キー'),
      'key',
    );
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.text('送信して読み取る'), findsOneWidget);
    expect(await GeminiService().getApiKey(), 'key');
  });

  testWidgets('重複は承認した項目だけ上書きし、新規は判定なしで入り、後から判定できる', (tester) async {
    await start(tester);
    await store.saveMedicine(med);
    await tab(tester, '薬');
    tester
        .state<NavigatorState>(find.byType(Navigator))
        .push(
          MaterialPageRoute<bool>(
            builder: (_) => ImportReviewScreen(
              store: store,
              found: const [
                ImportedMedicine(
                  name: 'テスト薬',
                  doseLabel: '2錠',
                  intervalMinutes: 480,
                ),
                ImportedMedicine(name: '新しい薬', maxPer24h: 3),
              ],
            ),
          ),
        );
    await tester.pumpAndSettle();
    expect(find.text('今: 6時間\n取り込み: 8時間'), findsOneWidget);
    await tester.tap(find.text('1回の量'));
    await tester.pump();

    final apply = find.text('取り込む');
    await tester.ensureVisible(apply);
    await tester.tap(apply);
    await tester.pumpAndSettle();
    final [updated, added] = store.medicines;
    expect(updated.id, 'm');
    expect(updated.doseLabel, '2錠');
    expect(updated.intervalMinutes, 360); // 承認していないので元のまま
    expect(added.name, '新しい薬');
    expect(added.intervalMinutes, isNull);
    expect(added.maxPer24h, 3);
    expect(added.tracked, isFalse);

    // 判定するには間隔が必要
    await tester.tap(find.byType(Switch).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('保存'));
    await tester.pump();
    expect(find.text('1分以上にしてください'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, '間隔（時間）'), '5');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(store.medicines.last.canEvaluate, isTrue);
    expect(MedStore(prefs).medicines.last.intervalMinutes, 300);
  });

  testWidgets('旧版のデータは判定ありで読め、判定を外しても記録は残る', (tester) async {
    await start(
      tester,
      saved: {
        'medlifehack.data.v1':
            '{"medicines":[{"id":"m","name":"旧データ","intervalMinutes":360}],'
            '"doses":[{"id":"d","medicineId":"m","time":0}]}',
      },
    );
    await tab(tester, '薬');
    expect(find.textContaining('グループなし'), findsOneWidget);
    expect(store.medicines.single.canEvaluate, isTrue);
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(store.medicines.single.canEvaluate, isFalse);
    expect(store.doses, hasLength(1));
    // 間隔が残っているので、スイッチだけで戻せる
    await tester.tap(find.byType(Switch));
    await tester.pumpAndSettle();
    expect(store.medicines.single.canEvaluate, isTrue);
  });

  testWidgets('処方元の病院を入力すると、薬・記録・履歴に出る', (tester) async {
    await start(tester);
    await store.saveMedicine(med);
    await store.saveGroup(group);
    store.recordDose('m', DateTime.now());
    await tab(tester, '薬');
    await tester.tap(find.text('テスト薬').last);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, '処方元の病院（任意）'),
      '工業会病院 内科',
    );
    await tester.ensureVisible(find.text('保存'));
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.textContaining('処方: 工業会病院 内科'), findsOneWidget);
    expect(MedStore(prefs).medicines.single.hospital, '工業会病院 内科');
    await tab(tester, '記録');
    expect(find.text('処方: 工業会病院 内科'), findsOneWidget);
    await tab(tester, '履歴');
    expect(find.text('工業会病院 内科'), findsOneWidget);
  });

  testWidgets('薬の名前だけを送って概要を取り込み、AIによるものと分かるように残す', (tester) async {
    final requests = <http.Request>[];
    var known = false;
    await start(
      tester,
      gemini: GeminiService(
        client: MockClient((request) async {
          requests.add(request);
          final answer = known
              ? {'known': true, 'effect': '痛みを抑える薬です。', 'cautions': null}
              : {'known': false};
          return http.Response.bytes(
            utf8.encode(
              jsonEncode({
                'candidates': [
                  {
                    'finishReason': 'STOP',
                    'content': {
                      'parts': [
                        {'text': jsonEncode(answer)},
                      ],
                    },
                  },
                ],
              }),
            ),
            200,
          );
        }),
      ),
    );
    await store.saveMedicine(med.copyWith(hospital: '工業会病院'));
    await tab(tester, '薬');
    await tester.tap(find.text('テスト薬'));
    await tester.pumpAndSettle();
    final ask = find.text('薬の名前からAIで概要を取り込む');
    await tester.ensureVisible(ask);

    // キーが無ければ送らず、設定へ案内する
    await tester.tap(ask);
    await tester.pumpAndSettle();
    expect(find.text('設定を開く'), findsOneWidget);
    expect(requests, isEmpty);

    await GeminiService().setApiKey('key');
    await tester.tap(ask);
    await tester.pumpAndSettle();
    expect(find.textContaining('分かりませんでした'), findsOneWidget);
    expect(requests.single.body, contains('テスト薬'));
    expect(requests.single.body, isNot(contains('工業会病院')));

    known = true;
    await tester.tap(ask);
    await tester.pumpAndSettle();
    await tester.tap(find.text('キャンセル'));
    await tester.pumpAndSettle();
    expect(find.textContaining('痛みを抑える'), findsNothing);
    await tester.tap(ask);
    await tester.pumpAndSettle();
    await tester.tap(find.text('取り込む'));
    await tester.pumpAndSettle();
    // 画面の外にある欄も検証し、そこまで戻す
    final hours = find.widgetWithText(TextFormField, '間隔（時間）');
    await tester.enterText(hours, '');
    await tester.ensureVisible(ask);
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(find.text('1分以上にしてください').hitTestable(), findsOneWidget);
    await tester.enterText(hours, '6');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    final saved = MedStore(prefs).medicines.single;
    expect(saved.summary, '【AIによる概要】\n\n痛みを抑える薬です。');
    expect(saved.intervalMinutes, 360);
  });

  testWidgets('記録の薬をタップすると、その薬の編集画面が開き、記録はされない', (tester) async {
    await start(tester);
    await store.saveMedicine(med);
    await store.saveMedicine(
      const Medicine(id: 'n', name: '二番目の薬', tracked: false),
    );
    await store.saveGroup(
      const DoseGroup(id: 'g', name: '朝食後', medicineIds: ['m', 'n']),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('二番目の薬'));
    await tester.pumpAndSettle();
    expect(find.text('薬を編集'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextFormField, '二番目の薬'), '直した薬');
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    // 保存すると記録の画面に戻る
    expect(find.text('2件すべて、今、投与した'), findsOneWidget);
    expect(find.text('直した薬'), findsOneWidget);
    expect(store.medicineById('m')!.name, 'テスト薬');
    expect(store.doses, isEmpty);
  });

  testWidgets('ダークモードはすぐ切り替わり、再起動後も残る', (tester) async {
    await start(tester);
    Brightness shown() =>
        Theme.of(tester.element(find.byType(Scaffold).last)).brightness;
    expect(shown(), Brightness.light);
    // 既定では端末の設定に合わせる
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pumpAndSettle();
    expect(shown(), Brightness.dark);

    await tab(tester, '薬');
    await tester.tap(find.byTooltip('設定'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('通常'));
    await tester.pumpAndSettle();
    expect(shown(), Brightness.light);
    expect(ThemeSetting(prefs).value, ThemeMode.light);
    await tester.tap(find.text('ダーク'));
    await tester.pumpAndSettle();
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;
    await tester.pumpAndSettle();
    expect(shown(), Brightness.dark);
    expect(ThemeSetting(prefs).value, ThemeMode.dark);
    await tester.tap(find.text('自動'));
    await tester.pumpAndSettle();
    expect(shown(), Brightness.light);
  });

  testWidgets('判定する薬がグループに無ければ、記録の画面で知らせる', (tester) async {
    await start(tester);
    await store.saveMedicine(med);
    await store.saveMedicine(
      const Medicine(id: 'n', name: '漏れた薬', intervalMinutes: 60),
    );
    await store.saveGroup(group);
    await tester.pumpAndSettle();
    expect(find.text('漏れた薬'), findsOneWidget);
    await tester.tap(find.text('漏れた薬'));
    await tester.pumpAndSettle();
    expect(find.text('グループを作る'), findsOneWidget);
  });

  testWidgets('グループの薬を1タップで記録し、NG の薬は除ける', (tester) async {
    await start(tester);
    await store.saveMedicine(med);
    await store.saveMedicine(
      const Medicine(id: 'n', name: '判定なし薬', tracked: false),
    );
    await store.saveMedicine(
      const Medicine(id: 'x', name: '別の薬', tracked: false),
    );
    await tab(tester, '薬');
    await tester.tap(find.text('グループを作る'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('保存'));
    await tester.pump();
    expect(find.text('薬を1つ以上選んでください'), findsOneWidget);
    await tester.tap(find.text('朝食後'));
    await tester.tap(find.text('テスト薬'));
    await tester.tap(find.text('判定なし薬'));
    await tester.pump();
    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();
    expect(MedStore(prefs).groups.single.medicineIds, ['m', 'n']);
    await tab(tester, '記録');

    // 1タップで、同じ時刻に全部を記録する
    final button = find.text('2件すべて、今、投与した');
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(store.doses.map((d) => d.medicineId).toSet(), {'m', 'n'});
    expect(store.doses[0].time, store.doses[1].time);
    // 取り消しもまとめて
    await tester.tap(find.text('取り消す'));
    await tester.pumpAndSettle();
    expect(store.doses, isEmpty);

    // NG の薬があれば確認する
    store.recordDose('m', DateTime.now().subtract(const Duration(hours: 1)));
    await tester.pumpAndSettle();
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(find.text('キャンセル'));
    await tester.pumpAndSettle();
    expect(store.doses, hasLength(1));
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(find.text('NGの薬を除いて記録'));
    await tester.pumpAndSettle();
    expect(store.doses, hasLength(2));
    expect(store.doses.first.medicineId, 'n');
    await tester.tap(button);
    await tester.pumpAndSettle();
    await tester.tap(find.text('NGの薬も含めて記録'));
    await tester.pumpAndSettle();
    expect(store.doses, hasLength(4));

    // 薬を消すとグループからも外れ、空になったグループは消える
    await store.deleteMedicine('m');
    expect(store.groups.single.medicineIds, ['n']);
    await store.deleteMedicine('n');
    expect(store.groups, isEmpty);
  });

  testWidgets('カメラと写真のどちらを選んだかに応じて起動する', (tester) async {
    final picker = _FakePicker();
    ImagePickerPlatform.instance = picker;
    await start(tester);
    await GeminiService().setApiKey('key');
    await tab(tester, '薬');
    await tester.tap(find.text('お薬手帳をカメラで撮影'));
    await tester.pumpAndSettle();
    expect(picker.calls, ['camera']);
    // 撮影をやめても画面に留まり、撮り直せる
    await tester.tap(find.text('撮影'));
    await tester.pumpAndSettle();
    expect(picker.calls, ['camera', 'camera']);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('お薬手帳の写真を選ぶ'));
    await tester.pumpAndSettle();
    expect(picker.calls.last, 'gallery');
  });
}

/// 何も選ばずに閉じた場合を模したピッカー。
class _FakePicker extends ImagePickerPlatform {
  final calls = <String>[];

  @override
  Future<XFile?> getImageFromSource({
    required ImageSource source,
    ImagePickerOptions options = const ImagePickerOptions(),
  }) async {
    calls.add(source.name);
    return null;
  }

  @override
  Future<List<XFile>> getMultiImageWithOptions({
    MultiImagePickerOptions options = const MultiImagePickerOptions(),
  }) async {
    calls.add('gallery');
    return [];
  }
}

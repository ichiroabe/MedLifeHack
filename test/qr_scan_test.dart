import 'dart:async';
import 'dart:convert';

import 'package:camera_platform_interface/camera_platform_interface.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:medlifehack/l10n/app_localizations.dart';
import 'package:medlifehack/screens/qr_scan_screen.dart';
import 'package:medlifehack/services/med_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late MedStore store;
  late _FakeCamera camera;
  Map<String, Object?>? decoded;
  Map<Object?, Object?>? sent;

  Future<void> open(WidgetTester tester, {bool denied = false}) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    CameraPlatform.instance = camera = _FakeCamera()..denied = denied;
    SharedPreferences.setMockInitialValues({});
    store = MedStore(await SharedPreferences.getInstance());
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
      const MethodChannel('medlifehack/qr'),
      (call) async {
        sent = call.arguments as Map<Object?, Object?>;
        return decoded;
      },
    );
    await tester.pumpWidget(
      MaterialApp(
        locale: const Locale('ja'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: QrScanScreen(store: store),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
  }

  Future<void> show(WidgetTester tester, Map<String, Object?>? qr) async {
    decoded = qr;
    camera.frames.add(_frame());
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Map<String, Object?> part(int index, String text) => {
    'bytes': ascii.encode(text),
    'index': index,
    'total': 2,
    'id': '9',
  };

  testWidgets('連結された QR コードを順に読むと、確認画面で登録できる', (tester) async {
    await open(tester);
    await show(tester, null);
    expect(find.textContaining('枠に入れてください'), findsOneWidget);
    // 枠の中（短い辺の8割の正方形）だけを、行末の余白を除いて送る
    expect(sent!['width'], 8);
    expect(sent!['height'], 8);
    expect((sent!['pixels']! as Uint8List).first, 1 * 24 + 6);

    // 連結でない QR コードでは、位置と個数に -1 が入る
    await show(tester, {
      ...part(-1, 'https://example.com/'),
      'total': -1,
      'id': '',
    });
    expect(find.text('お薬手帳のQRコードではありません'), findsOneWidget);

    await show(tester, part(1, 'ST,2,T,3,,1\r\n301,1,x,1,x,3,1\r\n'));
    expect(find.textContaining('2個のうち1個'), findsOneWidget);
    await show(tester, part(0, 'JAHISTC08,1\r\n201,1,TE'));

    expect(find.text('TEST'), findsWidgets);
    expect(find.textContaining('この端末の中だけ'), findsOneWidget);
    expect(store.medicines, isEmpty);
    await tester.ensureVisible(find.byType(FilledButton));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(store.medicines.single.name, 'TEST');
    expect(store.medicines.single.tracked, isFalse);
    expect(store.medicines.single.intervalMinutes, isNull);
    expect(camera.disposed, isTrue);
  });

  testWidgets('カメラを許可しなかったときは、案内とやり直しを出す', (tester) async {
    await open(tester, denied: true);
    expect(find.textContaining('カメラを許可してください'), findsOneWidget);
    camera.denied = false;
    await tester.tap(find.text('もう一度'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('枠に入れてください'), findsOneWidget);
  });
}

/// 幅20・高さ10で、1行24バイト（右の4バイトは余白）の映像。
CameraImageData _frame() => CameraImageData(
  format: const CameraImageFormat(ImageFormatGroup.yuv420, raw: 35),
  width: 20,
  height: 10,
  planes: [
    CameraImagePlane(
      bytes: Uint8List.fromList([for (var i = 0; i < 240; i++) i]),
      bytesPerRow: 24,
    ),
  ],
);

class _FakeCamera extends CameraPlatform {
  final frames = StreamController<CameraImageData>.broadcast();
  bool denied = false;
  bool disposed = false;

  @override
  Future<List<CameraDescription>> availableCameras() async => const [
    CameraDescription(
      name: '0',
      lensDirection: CameraLensDirection.back,
      sensorOrientation: 90,
    ),
  ];

  @override
  Future<int> createCameraWithSettings(
    CameraDescription description,
    MediaSettings settings,
  ) async {
    if (denied) throw PlatformException(code: 'CameraAccessDenied');
    return 1;
  }

  @override
  Stream<CameraInitializedEvent> onCameraInitialized(int id) => Stream.value(
    CameraInitializedEvent(
      id,
      1920,
      1080,
      ExposureMode.auto,
      false,
      FocusMode.auto,
      false,
    ),
  );

  @override
  Stream<CameraErrorEvent> onCameraError(int id) =>
      StreamController<CameraErrorEvent>.broadcast().stream;

  @override
  Stream<DeviceOrientationChangedEvent> onDeviceOrientationChanged() =>
      const Stream.empty();

  @override
  Future<void> initializeCamera(
    int id, {
    ImageFormatGroup imageFormatGroup = ImageFormatGroup.unknown,
  }) async {}

  @override
  bool supportsImageStreaming() => true;

  @override
  Stream<CameraImageData> onStreamedFrameAvailable(
    int id, {
    CameraImageStreamOptions? options,
  }) => frames.stream;

  @override
  Widget buildPreview(int id) => const SizedBox.expand();

  @override
  Future<void> dispose(int id) async => disposed = true;
}

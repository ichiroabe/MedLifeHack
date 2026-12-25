import 'dart:async';
import 'dart:math' as math;

import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../services/med_store.dart';
import '../services/notebook_qr.dart';
import '../services/qr_reader.dart';
import 'import_review_screen.dart';

/// お薬手帳の QR コードをカメラで読み取る画面。読み取りは端末内だけで行う。
class QrScanScreen extends StatefulWidget {
  const QrScanScreen({super.key, required this.store});

  final MedStore store;

  @override
  State<QrScanScreen> createState() => _QrScanScreenState();
}

class _QrScanScreenState extends State<QrScanScreen>
    with WidgetsBindingObserver {
  /// 映像の短い辺に対する、読み取り枠の大きさ。
  static const _frameRatio = 0.8;

  final _reader = QrReader();
  final _collector = NotebookQrCollector();
  CameraController? _camera;
  bool _starting = false;
  bool _failed = false;

  /// 画像の解析中、または読み終えて確認画面を開いているあいだは true。
  bool _busy = false;
  ScanResult? _last;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _camera?.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // 権限の確認画面でも inactive になるため、起動の途中では何もしない
    if (_starting) return;
    if (state == AppLifecycleState.inactive) {
      final camera = _camera;
      if (camera == null) return;
      setState(() => _camera = null);
      camera.dispose();
    } else if (state == AppLifecycleState.resumed &&
        _camera == null &&
        // 許可を断られた直後に、また許可を求めないようにする
        !_failed) {
      _start();
    }
  }

  Future<void> _start() async {
    if (_starting) return;
    _starting = true;
    CameraController? camera;
    try {
      final cameras = await availableCameras();
      camera = CameraController(
        cameras.firstWhere(
          (c) => c.lensDirection == CameraLensDirection.back,
          orElse: () => cameras.first,
        ),
        // 細かい QR コードを読めるよう 1080p で受け取る
        ResolutionPreset.veryHigh,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.yuv420,
      );
      await camera.initialize();
      if (!mounted) {
        await camera.dispose();
        return;
      }
      await camera.startImageStream(_onImage);
      if (!mounted) return;
      setState(() {
        _camera = camera;
        _failed = false;
      });
    } catch (e) {
      debugPrint('カメラを起動できませんでした: $e');
      await camera?.dispose();
      if (mounted) setState(() => _failed = true);
    } finally {
      _starting = false;
    }
  }

  Future<void> _onImage(CameraImage image) async {
    if (_busy || !mounted) return;
    _busy = true;
    try {
      final (pixels, size) = _crop(image);
      final symbol = await _reader.read(pixels, size, size);
      if (symbol != null && mounted) await _onSymbol(symbol);
    } finally {
      _busy = false;
    }
  }

  /// 枠の中だけを切り出す。隣の QR コードが写り込むと読めないため。
  static (Uint8List, int) _crop(CameraImage image) {
    // YUV の最初の面が明るさ
    final plane = image.planes.first;
    final size = (math.min(image.width, image.height) * _frameRatio).floor();
    final left = (image.width - size) ~/ 2;
    final top = (image.height - size) ~/ 2;
    final out = Uint8List(size * size);
    for (var y = 0; y < size; y++) {
      final start = (top + y) * plane.bytesPerRow + left;
      out.setRange(y * size, (y + 1) * size, plane.bytes, start);
    }
    return (out, size);
  }

  Future<void> _onSymbol(QrSymbol symbol) async {
    final before = _collector.progress;
    final result = _collector.add(symbol);
    if (result != _last || _collector.progress != before) {
      HapticFeedback.mediumImpact();
    }
    setState(() => _last = result);
    if (result != ScanResult.complete || _collector.medicines.isEmpty) return;

    await Navigator.pushReplacement(
      context,
      MaterialPageRoute<bool>(
        builder: (_) => ImportReviewScreen(
          store: widget.store,
          found: _collector.medicines,
          fromAi: false,
        ),
      ),
    );
  }

  String _message(AppLocalizations l) {
    final (read, total) = _collector.progress;
    return switch (_last) {
      null => l.qrHint,
      ScanResult.notNotebook => l.qrNotNotebook,
      ScanResult.partial => l.qrProgress(read, total),
      ScanResult.complete => l.qrNoMedicine,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final camera = _camera;
    return Scaffold(
      appBar: AppBar(title: Text(l.importQr)),
      body: _failed
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(l.cameraDenied, textAlign: TextAlign.center),
                    const SizedBox(height: 16),
                    FilledButton(onPressed: _start, child: Text(l.retry)),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Text(
                    _message(l),
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Expanded(
                  child: Center(
                    child: camera == null
                        ? const CircularProgressIndicator()
                        : CameraPreview(
                            camera,
                            child: LayoutBuilder(
                              builder: (_, box) => Center(
                                child: Container(
                                  width: box.biggest.shortestSide * _frameRatio,
                                  height:
                                      box.biggest.shortestSide * _frameRatio,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 3,
                                    ),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ),
                ),
              ],
            ),
    );
  }
}

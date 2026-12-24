import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/app_localizations.dart';
import '../services/gemini_service.dart';
import '../services/med_store.dart';
import '../services/medicine_import.dart';
import 'import_review_screen.dart';
import 'settings_screen.dart';

/// お薬手帳の写真を選び、Gemini に読み取らせる画面。
class MedicineImportScreen extends StatefulWidget {
  const MedicineImportScreen({
    super.key,
    required this.store,
    required this.gemini,
    required this.source,
  });

  final MedStore store;
  final GeminiService gemini;

  /// 画面を開いてすぐに起動する、写真の取得元。
  final ImageSource source;

  @override
  State<MedicineImportScreen> createState() => _MedicineImportScreenState();
}

class _MedicineImportScreenState extends State<MedicineImportScreen> {
  // 小さな文字が読める範囲で、送信量を抑える
  static const _maxSize = 2400.0;
  static const _quality = 88;

  final _picker = ImagePicker();
  final _images = <({Uint8List bytes, String mimeType})>[];
  bool? _hasKey;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    await _checkKey();
    // キーが無ければ撮影しても読み取れないので、先に設定へ案内する
    if (mounted && _hasKey == true) await _pick(widget.source);
  }

  Future<void> _checkKey() async {
    final key = await widget.gemini.getApiKey();
    if (mounted) setState(() => _hasKey = key.isNotEmpty);
  }

  Future<void> _openSettings() async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => SettingsScreen(gemini: widget.gemini),
      ),
    );
    await _checkKey();
  }

  Future<void> _pick(ImageSource source) async {
    final l = AppLocalizations.of(context);
    try {
      final files = source == ImageSource.camera
          ? [
              ?await _picker.pickImage(
                source: source,
                maxWidth: _maxSize,
                maxHeight: _maxSize,
                imageQuality: _quality,
              ),
            ]
          : await _picker.pickMultiImage(
              maxWidth: _maxSize,
              maxHeight: _maxSize,
              imageQuality: _quality,
            );
      for (final f in files) {
        final bytes = await f.readAsBytes();
        _images.add((bytes: bytes, mimeType: _mimeType(bytes)));
        // 薬の情報が写ったコピーをアプリのキャッシュに残さない（元の写真は消えない）
        try {
          await File(f.path).delete();
        } catch (_) {}
      }
      if (mounted) setState(() => _error = null);
    } catch (e) {
      if (mounted) setState(() => _error = '${l.cannotPick}\n$e');
    }
  }

  static String _mimeType(Uint8List b) {
    if (b.length > 12) {
      if (b[0] == 0x89 && b[1] == 0x50) return 'image/png';
      if (b[0] == 0x52 && b[8] == 0x57) return 'image/webp';
      if (String.fromCharCodes(b, 4, 8) == 'ftyp') return 'image/heic';
    }
    return 'image/jpeg';
  }

  Future<void> _analyze() async {
    final l = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    List<ImportedMedicine>? found;
    String? error;
    try {
      found = await widget.gemini.readMedicines(_images);
      if (found.isEmpty) error = l.noMedicineFound;
    } catch (e) {
      error = '${l.importFailed}\n$e';
    }
    // 読み取り中に戻った場合は何もしない
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
    if (error != null) return;
    final done = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => ImportReviewScreen(store: widget.store, found: found!),
      ),
    );
    if (done == true && mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final theme = Theme.of(context);
    const gap = SizedBox(height: 16);
    return Scaffold(
      appBar: AppBar(title: Text(l.importFromPhoto)),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_hasKey == false) ...[
            Text(l.noApiKey),
            const SizedBox(height: 8),
            FilledButton(onPressed: _openSettings, child: Text(l.openSettings)),
          ] else if (_hasKey == true) ...[
            Text(l.importPrivacy),
            gap,
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : () => _pick(ImageSource.camera),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(l.takePhoto),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _busy ? null : () => _pick(ImageSource.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(l.pickPhotos),
                  ),
                ),
              ],
            ),
            for (final image in _images)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Stack(
                  alignment: Alignment.topRight,
                  children: [
                    Center(
                      child: Image.memory(
                        image.bytes,
                        height: 240,
                        errorBuilder: (_, _, _) =>
                            const Icon(Icons.image_outlined, size: 96),
                      ),
                    ),
                    IconButton.filledTonal(
                      onPressed: _busy
                          ? null
                          : () => setState(() => _images.remove(image)),
                      tooltip: l.removePhoto,
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
            gap,
            if (_error != null) ...[
              Text(_error!, style: TextStyle(color: theme.colorScheme.error)),
              gap,
            ],
            if (_busy)
              Column(
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 8),
                  Text(l.analyzing),
                ],
              )
            else
              FilledButton(
                onPressed: _images.isEmpty ? null : _analyze,
                child: Text(l.analyze),
              ),
          ],
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../services/gemini_service.dart';
import '../services/theme_setting.dart';

/// AI (Gemini) の設定。
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.gemini});

  final GeminiService gemini;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _key = TextEditingController();
  final _model = TextEditingController();
  bool _obscure = true;
  bool _ready = false;
  bool _fetching = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final key = await widget.gemini.getApiKey();
    final model = await widget.gemini.getModel();
    if (!mounted) return;
    setState(() {
      _key.text = key;
      _model.text = model;
      _ready = true;
    });
  }

  @override
  void dispose() {
    _key.dispose();
    _model.dispose();
    super.dispose();
  }

  void _message(String text) => ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));

  Future<void> _save() async {
    final l = AppLocalizations.of(context);
    try {
      await widget.gemini.setApiKey(_key.text.trim());
      await widget.gemini.setModel(_model.text.trim());
      if (!mounted) return;
      _message(l.settingsSaved);
      Navigator.pop(context);
    } catch (e) {
      if (mounted) _message('$e');
    }
  }

  Future<void> _chooseModel() async {
    setState(() => _fetching = true);
    try {
      final models = await widget.gemini.listModels(_key.text.trim());
      if (!mounted) return;
      final chosen = await showDialog<String>(
        context: context,
        builder: (context) => SimpleDialog(
          title: Text(AppLocalizations.of(context).model),
          children: [
            for (final m in models)
              SimpleDialogOption(
                onPressed: () => Navigator.pop(context, m),
                child: Text(m),
              ),
          ],
        ),
      );
      if (chosen != null) _model.text = chosen;
    } catch (e) {
      if (mounted) _message('$e');
    } finally {
      if (mounted) setState(() => _fetching = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final text = Theme.of(context).textTheme;
    final theme = ThemeSetting.of(context);
    const gap = SizedBox(height: 16);
    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: !_ready
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(l.appearance, style: text.titleMedium),
                Text(l.appearanceBody, style: text.bodySmall),
                const SizedBox(height: 8),
                SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(
                      value: ThemeMode.system,
                      icon: const Icon(Icons.phone_android),
                      label: Text(l.themeSystem),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      icon: const Icon(Icons.light_mode_outlined),
                      label: Text(l.themeLight),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      icon: const Icon(Icons.dark_mode_outlined),
                      label: Text(l.themeDark),
                    ),
                  ],
                  selected: {theme.value},
                  onSelectionChanged: (s) => theme.select(s.single),
                ),
                const SizedBox(height: 32),
                Text(l.aiSettings, style: text.titleMedium),
                Text(l.aiSettingsBody, style: text.bodySmall),
                gap,
                TextField(
                  controller: _key,
                  obscureText: _obscure,
                  autocorrect: false,
                  enableSuggestions: false,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: l.apiKey,
                    helperText: l.apiKeyHelp,
                    helperMaxLines: 4,
                    border: const OutlineInputBorder(),
                    suffixIcon: IconButton(
                      onPressed: () => setState(() => _obscure = !_obscure),
                      tooltip: _obscure ? l.showKey : l.hideKey,
                      icon: Icon(
                        _obscure ? Icons.visibility : Icons.visibility_off,
                      ),
                    ),
                  ),
                ),
                gap,
                TextField(
                  controller: _model,
                  autocorrect: false,
                  decoration: InputDecoration(
                    labelText: l.model,
                    hintText: GeminiService.defaultModel,
                    border: const OutlineInputBorder(),
                  ),
                ),
                TextButton(
                  onPressed: _fetching || _key.text.trim().isEmpty
                      ? null
                      : _chooseModel,
                  child: Text(l.fetchModels),
                ),
                gap,
                FilledButton(onPressed: _save, child: Text(l.save)),
                gap,
                Text(l.importPrivacy, style: text.bodySmall),
              ],
            ),
    );
  }
}

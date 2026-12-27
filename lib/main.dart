import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'l10n/app_localizations.dart';
import 'screens/history_screen.dart';
import 'screens/home_screen.dart';
import 'screens/medicines_screen.dart';
import 'screens/stats_screen.dart';
import 'services/gemini_service.dart';
import 'services/med_store.dart';
import 'services/theme_setting.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(
    MedLifeHackApp(
      store: MedStore(prefs),
      gemini: GeminiService(),
      theme: ThemeSetting(prefs),
    ),
  );
}

class MedLifeHackApp extends StatelessWidget {
  const MedLifeHackApp({
    super.key,
    required this.store,
    required this.gemini,
    required this.theme,
  });

  final MedStore store;
  final GeminiService gemini;
  final ThemeSetting theme;

  ThemeData _theme(Brightness brightness) => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: const Color(0xFF0B7A75),
      brightness: brightness,
    ),
  );

  @override
  Widget build(BuildContext context) => ThemeSettingScope(
    setting: theme,
    child: Builder(builder: _app),
  );

  Widget _app(BuildContext context) => MaterialApp(
    title: 'MedLifeHack',
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    themeMode: ThemeSetting.of(context).value,
    localizationsDelegates: const [
      AppLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    // 先頭が既定。日本語・英語以外の端末では日本語で表示する
    supportedLocales: const [Locale('ja'), Locale('en')],
    home: MainShell(store: store, gemini: gemini),
  );
}

class MainShell extends StatefulWidget {
  const MainShell({super.key, required this.store, required this.gemini});

  final MedStore store;
  final GeminiService gemini;

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) => Scaffold(
        body: switch (_index) {
          0 => HomeScreen(
            store: widget.store,
            gemini: widget.gemini,
            onManage: () => setState(() => _index = 3),
          ),
          1 => HistoryScreen(store: widget.store),
          2 => StatsScreen(store: widget.store),
          _ => MedicinesScreen(store: widget.store, gemini: widget.gemini),
        },
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (i) => setState(() => _index = i),
          destinations: [
            NavigationDestination(
              icon: const Icon(Icons.check_circle_outline),
              selectedIcon: const Icon(Icons.check_circle),
              label: l.navRecord,
            ),
            NavigationDestination(
              icon: const Icon(Icons.history),
              label: l.navHistory,
            ),
            NavigationDestination(
              icon: const Icon(Icons.bar_chart),
              label: l.navStats,
            ),
            NavigationDestination(
              icon: const Icon(Icons.medication_outlined),
              selectedIcon: const Icon(Icons.medication),
              label: l.navMedicines,
            ),
          ],
        ),
      ),
    );
  }
}

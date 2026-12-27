import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 通常 / ダークモードの設定。既定は端末の設定に合わせる。
class ThemeSetting extends ValueNotifier<ThemeMode> {
  ThemeSetting(this._prefs)
    : super(
        ThemeMode.values.asNameMap()[_prefs.getString(_key)] ??
            ThemeMode.system,
      );

  static const _key = 'theme_mode';

  final SharedPreferences _prefs;

  /// 切り替えて保存する。
  Future<void> select(ThemeMode mode) {
    value = mode;
    return _prefs.setString(_key, mode.name);
  }

  static ThemeSetting of(BuildContext context) => context
      .dependOnInheritedWidgetOfExactType<ThemeSettingScope>()!
      .notifier!;
}

/// どの画面からも [ThemeSetting.of] で設定を使えるようにする。
class ThemeSettingScope extends InheritedNotifier<ThemeSetting> {
  const ThemeSettingScope({
    super.key,
    required ThemeSetting setting,
    required super.child,
  }) : super(notifier: setting);
}

import 'package:shared_preferences/shared_preferences.dart';

import 'package:manabi/features/settings/models/app_locale.dart';
import 'package:manabi/features/settings/models/app_color_scheme.dart';
import 'package:manabi/features/settings/models/app_theme_mode.dart';

final class SettingsSnapshot {
  const SettingsSnapshot({
    required this.locale,
    required this.themeMode,
    required this.colorScheme,
  });
  final AppLocale locale;
  final AppThemeMode themeMode;
  final AppColorScheme colorScheme;
}

abstract interface class SettingsRepository {
  Future<SettingsSnapshot> read();
  Future<void> saveLocale(AppLocale locale);
  Future<void> saveThemeMode(AppThemeMode themeMode);
  Future<void> saveColorScheme(AppColorScheme colorScheme);
}

final class SharedPreferencesSettingsRepository implements SettingsRepository {
  SharedPreferencesSettingsRepository(
    this._preferences, {
    this.defaultLocale = AppLocale.fa,
  });
  final AppLocale defaultLocale;

  static const _localeKey = 'settings.locale';
  static const _themeModeKey = 'settings.theme_mode';
  static const _colorSchemeKey = 'settings.color_scheme';
  final SharedPreferencesAsync _preferences;

  @override
  Future<SettingsSnapshot> read() async {
    final localeName = await _preferences.getString(_localeKey);
    final themeModeName = await _preferences.getString(_themeModeKey);
    final colorSchemeName = await _preferences.getString(_colorSchemeKey);
    return SettingsSnapshot(
      locale: _locale(localeName),
      themeMode: _themeMode(themeModeName),
      colorScheme: _colorScheme(colorSchemeName),
    );
  }

  @override
  Future<void> saveLocale(AppLocale locale) =>
      _preferences.setString(_localeKey, locale.name);

  @override
  Future<void> saveThemeMode(AppThemeMode themeMode) =>
      _preferences.setString(_themeModeKey, themeMode.name);

  @override
  Future<void> saveColorScheme(AppColorScheme colorScheme) =>
      _preferences.setString(_colorSchemeKey, colorScheme.name);

  AppLocale _locale(String? value) => switch (value) {
    'en' => AppLocale.en,
    'fa' => AppLocale.fa,
    _ => defaultLocale,
  };

  AppThemeMode _themeMode(String? value) => switch (value) {
    'light' => AppThemeMode.light,
    'dark' => AppThemeMode.dark,
    _ => AppThemeMode.system,
  };

  AppColorScheme _colorScheme(String? value) => switch (value) {
    'sand' => AppColorScheme.sand,
    'mist' || 'harbor' || 'youngMale' => AppColorScheme.mist,
    'sage' => AppColorScheme.sage,
    'lavender' || 'prism' || 'unisex' => AppColorScheme.lavender,
    'rose' || 'blossom' || 'youngFemale' => AppColorScheme.rose,
    'porcelain' => AppColorScheme.porcelain,
    'midnight' => AppColorScheme.midnight,
    'charcoal' => AppColorScheme.charcoal,
    'obsidian' => AppColorScheme.obsidian,
    _ => AppColorScheme.paper,
  };
}

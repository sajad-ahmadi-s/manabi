part of 'settings_cubit.dart';

enum SettingsStatus { initial, loading, saving, success, error }

@MappableClass()
final class SettingsState with SettingsStateMappable {
  const SettingsState({
    this.status = SettingsStatus.initial,
    this.locale = AppLocale.fa,
    this.themeMode = AppThemeMode.system,
    this.colorScheme = AppColorScheme.paper,
    this.errorMessage,
  });

  final SettingsStatus status;
  final AppLocale locale;
  final AppThemeMode themeMode;
  final AppColorScheme colorScheme;
  final String? errorMessage;
}

import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:azmoon_saz/features/settings/data/settings_repository.dart';
import 'package:azmoon_saz/features/settings/models/app_locale.dart';
import 'package:azmoon_saz/features/settings/models/app_color_scheme.dart';
import 'package:azmoon_saz/features/settings/models/app_theme_mode.dart';

part 'settings_state.dart';
part 'settings_cubit.mapper.dart';

final class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(
    this._repository, {
    SettingsState initialState = const SettingsState(),
  }) : super(initialState);

  final SettingsRepository _repository;

  Future<void> load() async {
    emit(state.copyWith(status: SettingsStatus.loading, errorMessage: null));
    try {
      final snapshot = await _repository.read();
      emit(
        state.copyWith(
          status: SettingsStatus.success,
          locale: snapshot.locale,
          themeMode: snapshot.themeMode,
          colorScheme: snapshot.colorScheme,
        ),
      );
    } on Exception {
      emit(state.copyWith(status: SettingsStatus.error, errorMessage: 'load'));
    }
  }

  Future<void> selectLocale(AppLocale locale) async {
    emit(state.copyWith(locale: locale, status: SettingsStatus.loading));
    try {
      await _repository.saveLocale(locale);
      emit(state.copyWith(status: SettingsStatus.success, errorMessage: null));
    } on Exception {
      emit(state.copyWith(status: SettingsStatus.error, errorMessage: 'save'));
    }
  }

  Future<void> selectThemeMode(AppThemeMode themeMode) async {
    emit(state.copyWith(themeMode: themeMode, status: SettingsStatus.loading));
    try {
      await _repository.saveThemeMode(themeMode);
      emit(state.copyWith(status: SettingsStatus.success, errorMessage: null));
    } on Exception {
      emit(state.copyWith(status: SettingsStatus.error, errorMessage: 'save'));
    }
  }

  Future<void> selectColorScheme(AppColorScheme colorScheme) async {
    emit(
      state.copyWith(colorScheme: colorScheme, status: SettingsStatus.loading),
    );
    try {
      await _repository.saveColorScheme(colorScheme);
      emit(state.copyWith(status: SettingsStatus.success, errorMessage: null));
    } on Exception {
      emit(state.copyWith(status: SettingsStatus.error, errorMessage: 'save'));
    }
  }
}

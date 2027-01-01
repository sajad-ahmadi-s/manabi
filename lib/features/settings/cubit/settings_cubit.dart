import 'package:dart_mappable/dart_mappable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:manabi/features/settings/data/settings_repository.dart';
import 'package:manabi/features/settings/models/app_locale.dart';
import 'package:manabi/features/settings/models/app_color_scheme.dart';
import 'package:manabi/features/settings/models/app_theme_mode.dart';

part 'settings_state.dart';
part 'settings_cubit.mapper.dart';

final class SettingsCubit extends Cubit<SettingsState> {
  SettingsCubit(
    this._repository, {
    SettingsState initialState = const SettingsState(),
  }) : super(initialState);

  final SettingsRepository _repository;

  Future<void> load() async {
    if (isClosed || _busy) return;
    emit(state.copyWith(status: SettingsStatus.loading, errorMessage: null));
    try {
      final snapshot = await _repository.read();
      if (isClosed) return;
      emit(
        state.copyWith(
          status: SettingsStatus.success,
          locale: snapshot.locale,
          themeMode: snapshot.themeMode,
          colorScheme: snapshot.colorScheme,
        ),
      );
    } on Object {
      if (isClosed) return;
      emit(state.copyWith(status: SettingsStatus.error, errorMessage: 'load'));
    }
  }

  bool get _busy =>
      state.status == SettingsStatus.loading ||
      state.status == SettingsStatus.saving;

  Future<void> selectLocale(AppLocale locale) => _save(
    state.copyWith(locale: locale),
    () => _repository.saveLocale(locale),
  );

  Future<void> selectThemeMode(AppThemeMode mode) => _save(
    state.copyWith(themeMode: mode),
    () => _repository.saveThemeMode(mode),
  );

  Future<void> selectColorScheme(AppColorScheme scheme) => _save(
    state.copyWith(colorScheme: scheme),
    () => _repository.saveColorScheme(scheme),
  );

  Future<void> _save(SettingsState next, Future<void> Function() write) async {
    if (isClosed || _busy || state.errorMessage == 'load') return;
    final previous = state;
    emit(next.copyWith(status: SettingsStatus.saving, errorMessage: null));
    try {
      await write();
      if (!isClosed) emit(state.copyWith(status: SettingsStatus.success));
    } on Object {
      if (!isClosed) {
        emit(
          previous.copyWith(status: SettingsStatus.error, errorMessage: 'save'),
        );
      }
    }
  }
}

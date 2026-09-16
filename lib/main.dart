import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:azmoon_saz/app/app_dependencies.dart';
import 'package:azmoon_saz/app/app_bootstrap.dart';
import 'package:azmoon_saz/core/network/api_configuration.dart';
import 'package:azmoon_saz/features/settings/cubit/settings_cubit.dart';
import 'package:azmoon_saz/features/settings/data/settings_repository.dart';
import 'package:azmoon_saz/features/authentication/cubit/authentication_cubit.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = SharedPreferencesAsync();
  final dependencies = AppDependencies.create(
    preferences: preferences,
    apiConfiguration: ApiConfiguration.fromEnvironment(),
  );
  final settingsCubit = SettingsCubit(
    SharedPreferencesSettingsRepository(preferences),
  );
  final authenticationCubit = AuthenticationCubit(
    dependencies.authenticationRepository,
  );
  runApp(
    AppBootstrap(
      settingsCubit: settingsCubit,
      settingsReady: settingsCubit.load(),
      authenticationCubit: authenticationCubit,
      authenticationReady: authenticationCubit.restoreSession(),
      dependencies: dependencies,
    ),
  );
}

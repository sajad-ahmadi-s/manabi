import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app_dependencies.dart';
import 'app/app_bootstrap.dart';
import 'core/network/api_configuration.dart';
import 'features/settings/cubit/settings_cubit.dart';
import 'features/settings/data/settings_repository.dart';
import 'features/authentication/cubit/authentication_cubit.dart';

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

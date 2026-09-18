import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:azmoon_saz/app/app_dependencies.dart';
import 'package:azmoon_saz/app/app_bootstrap.dart';
import 'package:azmoon_saz/core/network/api_configuration.dart';
import 'package:azmoon_saz/features/settings/cubit/settings_cubit.dart';
import 'package:azmoon_saz/features/settings/data/settings_repository.dart';
import 'package:azmoon_saz/features/authentication/cubit/authentication_cubit.dart';
import 'package:azmoon_saz/core/connectivity/connectivity_cubit.dart';
import 'package:azmoon_saz/core/connectivity/connectivity_monitor.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = SharedPreferencesAsync();
  final settingsRepository = SharedPreferencesSettingsRepository(preferences);
  final settingsSnapshot = await settingsRepository.read();
  final apiConfiguration = ApiConfiguration.fromEnvironment();
  final dependencies = AppDependencies.create(
    preferences: preferences,
    apiConfiguration: apiConfiguration,
  );
  final settingsCubit = SettingsCubit(
    settingsRepository,
    initialState: SettingsState(
      status: SettingsStatus.success,
      locale: settingsSnapshot.locale,
      themeMode: settingsSnapshot.themeMode,
      colorScheme: settingsSnapshot.colorScheme,
    ),
  );
  final authenticationCubit = AuthenticationCubit(
    dependencies.authenticationRepository,
  );
  final connectivityCubit = ConnectivityCubit(
    ConnectivityMonitor(probeUri: apiConfiguration.baseUri),
  )..check();
  runApp(
    AppBootstrap(
      settingsCubit: settingsCubit,
      settingsReady: settingsCubit.load(),
      authenticationCubit: authenticationCubit,
      authenticationReady: authenticationCubit.restoreSession(),
      connectivityCubit: connectivityCubit,
      remoteMode: apiConfiguration.isRemoteEnabled,
      dependencies: dependencies,
    ),
  );
}

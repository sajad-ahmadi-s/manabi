import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app_bootstrap.dart';
import 'features/settings/cubit/settings_cubit.dart';
import 'features/settings/data/settings_repository.dart';
import 'features/authentication/cubit/authentication_cubit.dart';
import 'features/authentication/data/authentication_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final settingsCubit = SettingsCubit(
    SharedPreferencesSettingsRepository(SharedPreferencesAsync()),
  );
  final authenticationCubit = AuthenticationCubit(
    LocalAuthenticationRepository(SharedPreferencesAsync()),
  );
  runApp(
    AppBootstrap(
      settingsCubit: settingsCubit,
      settingsReady: settingsCubit.load(),
      authenticationCubit: authenticationCubit,
      authenticationReady: authenticationCubit.restoreSession(),
    ),
  );
}

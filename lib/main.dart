import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/app.dart';
import 'features/settings/cubit/settings_cubit.dart';
import 'features/settings/data/settings_repository.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  final settingsCubit = SettingsCubit(
    SharedPreferencesSettingsRepository(SharedPreferencesAsync()),
  )..load();
  runApp(BlocProvider.value(value: settingsCubit, child: const AzmoonSazApp()));
}

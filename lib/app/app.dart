import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../features/settings/cubit/settings_cubit.dart';
import '../features/settings/models/app_theme_mode.dart';
import '../features/dashboard/cubit/dashboard_cubit.dart';
import '../features/dashboard/data/dashboard_repository.dart';
import '../features/dashboard/view/dashboard_page.dart';
import 'l10n/app_localizations.dart';
import 'theme/app_theme.dart';

final class AzmoonSazApp extends StatelessWidget {
  const AzmoonSazApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, settings) => MaterialApp(
        debugShowCheckedModeBanner: false,
        onGenerateTitle: (context) => AppLocalizations.of(context)!.appTitle,
        locale: Locale(settings.locale.name),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        theme: AppTheme.light(settings.colorScheme),
        darkTheme: AppTheme.dark(settings.colorScheme),
        themeMode: switch (settings.themeMode) {
          AppThemeMode.system => ThemeMode.system,
          AppThemeMode.light => ThemeMode.light,
          AppThemeMode.dark => ThemeMode.dark,
        },
        home: BlocProvider(
          create: (_) => DashboardCubit(DemoDashboardRepository())..load(),
          child: const DashboardPage(),
        ),
      ),
    );
  }
}

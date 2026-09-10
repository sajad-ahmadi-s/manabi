import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/settings/cubit/settings_cubit.dart';
import '../features/authentication/cubit/authentication_cubit.dart';
import '../features/authentication/models/account_role.dart';
import '../features/authentication/view/authentication_page.dart';
import '../features/settings/models/app_theme_mode.dart';
import '../features/dashboard/cubit/dashboard_cubit.dart';
import '../features/dashboard/data/dashboard_repository.dart';
import '../features/dashboard/data/local_dashboard_repository.dart';
import '../features/dashboard/view/dashboard_page.dart';
import 'l10n/app_localizations.dart';
import 'theme/app_theme.dart';

final class AzmoonSazApp extends StatelessWidget {
  const AzmoonSazApp({super.key, this.authenticationCubit});

  final AuthenticationCubit? authenticationCubit;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      builder: (context, settings) {
        final home = authenticationCubit == null
            ? BlocProvider(
                create: (_) =>
                    DashboardCubit(DemoDashboardRepository())..load(),
                child: const DashboardPage(),
              )
            : BlocBuilder<AuthenticationCubit, AuthenticationState>(
                bloc: authenticationCubit,
                builder: (context, authentication) =>
                    switch (authentication.status) {
                      AuthenticationStatus.initial ||
                      AuthenticationStatus.loading => const Center(
                        child: CircularProgressIndicator(),
                      ),
                      AuthenticationStatus.error => const AuthenticationPage(),
                      AuthenticationStatus.success
                          when authentication.session == null =>
                        const AuthenticationPage(),
                      AuthenticationStatus.success => BlocProvider(
                        create: (_) => DashboardCubit(
                          LocalDashboardRepository(
                            preferences: SharedPreferencesAsync(),
                            ownerId: authentication.session!.userId,
                            canManageExams:
                                authentication.session!.role.canManageExams,
                          ),
                        )..load(),
                        child: DashboardPage(
                          canManageExams:
                              authentication.session!.role.canManageExams,
                        ),
                      ),
                    },
              );
        return MaterialApp(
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
          home: home,
        );
      },
    );
  }
}

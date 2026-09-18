import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:azmoon_saz/features/settings/cubit/settings_cubit.dart';
import 'package:azmoon_saz/core/connectivity/connectivity_cubit.dart';
import 'package:azmoon_saz/features/authentication/cubit/authentication_cubit.dart';
import 'package:azmoon_saz/features/authentication/models/account_role.dart';
import 'package:azmoon_saz/features/authentication/view/authentication_page.dart';
import 'package:azmoon_saz/features/settings/models/app_theme_mode.dart';
import 'package:azmoon_saz/features/settings/models/app_color_scheme.dart';
import 'package:azmoon_saz/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:azmoon_saz/features/dashboard/data/dashboard_repository.dart';
import 'package:azmoon_saz/features/dashboard/data/local_dashboard_repository.dart';
import 'package:azmoon_saz/features/dashboard/view/dashboard_page.dart';
import 'package:azmoon_saz/app/app_dependencies.dart';
import 'package:azmoon_saz/app/l10n/app_localizations.dart';
import 'package:azmoon_saz/app/theme/app_theme.dart';
import 'package:azmoon_saz/app/theme/no_overscroll_scroll_behavior.dart';
import 'package:azmoon_saz/app/theme/tokens/app_color_tokens.dart';

final class AzmoonSazApp extends StatelessWidget {
  const AzmoonSazApp({
    super.key,
    this.authenticationCubit,
    this.dependencies,
    this.connectivityCubit,
  });

  final AuthenticationCubit? authenticationCubit;
  final AppDependencies? dependencies;
  final ConnectivityCubit? connectivityCubit;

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
                      AuthenticationStatus.restoring =>
                        const _AuthenticationLoadingPage(),
                      AuthenticationStatus.loading ||
                      AuthenticationStatus.error => const AuthenticationPage(),
                      AuthenticationStatus.success
                          when authentication.session == null =>
                        const AuthenticationPage(),
                      AuthenticationStatus.success
                          when !authentication.session!.role.canManageExams &&
                              dependencies?.attemptRepository.isServerBacked ==
                                  true =>
                        BlocProvider(
                          create: (_) => DashboardCubit(
                            dependencies!.studentDashboardRepository,
                          )..load(),
                          child: DashboardPage(
                            canManageExams: false,
                            isRemoteStudentMode: true,
                            studentDisplayName:
                                authentication.session!.displayName,
                          ),
                        ),
                      AuthenticationStatus.success => BlocProvider(
                        create: (_) => DashboardCubit(
                          dependencies?.dashboardRepositoryFor(
                                authentication.session!,
                              ) ??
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
                          examRepository: dependencies?.examRepository,
                        ),
                      ),
                    },
              );
        return UiTheme(
          data: _uiThemeFor(settings.colorScheme, settings.themeMode),
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            scrollBehavior: const NoOverscrollScrollBehavior(),
            onGenerateTitle: (context) =>
                AppLocalizations.of(context)!.appTitle,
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
            home: connectivityCubit == null
                ? home
                : _ConnectivityAwareHome(child: home),
          ),
        );
      },
    );
  }
}

final class _ConnectivityAwareHome extends StatelessWidget {
  const _ConnectivityAwareHome({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConnectivityCubit, ConnectivityState>(
      builder: (context, connectivity) {
        return Column(
          children: [
            if (connectivity.isDisconnected) const _OfflineBanner(),
            Expanded(child: child),
          ],
        );
      },
    );
  }
}

final class _OfflineBanner extends StatelessWidget {
  const _OfflineBanner();

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.errorContainer,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(16, 8, 8, 8),
          child: Row(
            children: [
              Icon(Icons.wifi_off_rounded, color: scheme.onErrorContainer),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  text.offlineBanner,
                  style: TextStyle(color: scheme.onErrorContainer),
                ),
              ),
              TextButton(
                onPressed: () => context.read<ConnectivityCubit>().check(),
                child: Text(text.offlineRetry),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

UiThemeData _uiThemeFor(AppColorScheme scheme, AppThemeMode mode) {
  final isDark = switch (mode) {
    AppThemeMode.dark => true,
    AppThemeMode.light => false,
    AppThemeMode.system =>
      WidgetsBinding.instance.platformDispatcher.platformBrightness ==
          Brightness.dark,
  };
  if (isDark) {
    return UiThemeData.darkFrom(
      accentColor: AppColorTokens.resolve(scheme).seed,
    );
  }
  return _uiLightThemeFor(scheme);
}

UiThemeData _uiLightThemeFor(AppColorScheme scheme) {
  return switch (scheme) {
    AppColorScheme.paper => const UiThemeData.paper(),
    AppColorScheme.sand => const UiThemeData.sand(),
    AppColorScheme.mist => const UiThemeData.mist(),
    AppColorScheme.sage => const UiThemeData.sage(),
    AppColorScheme.lavender => const UiThemeData.lavender(),
    AppColorScheme.rose => const UiThemeData.rose(),
    AppColorScheme.porcelain => const UiThemeData.porcelain(),
    AppColorScheme.midnight => const UiThemeData.midnight(),
    AppColorScheme.charcoal => const UiThemeData.charcoal(),
    AppColorScheme.obsidian => const UiThemeData.obsidian(),
  };
}

final class _AuthenticationLoadingPage extends StatelessWidget {
  const _AuthenticationLoadingPage();

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: UiTheme.of(context).colors.cream0,
    body: const Center(child: CircularProgressIndicator()),
  );
}

import 'package:manabi/app/widgets/app_toast.dart';
import 'package:manabi/app/widgets/app_action.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:manabi/features/settings/cubit/settings_cubit.dart';
import 'package:manabi/core/connectivity/connectivity_cubit.dart';
import 'package:manabi/features/authentication/cubit/authentication_cubit.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/authentication/view/authentication_page.dart';
import 'package:manabi/features/settings/models/app_theme_mode.dart';
import 'package:manabi/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:manabi/features/dashboard/data/dashboard_repository.dart';
import 'package:manabi/features/dashboard/data/local_dashboard_repository.dart';
import 'package:manabi/features/dashboard/view/dashboard_page.dart';
import 'package:manabi/app/app_dependencies.dart';
import 'package:manabi/app/widgets/startup_page.dart';
import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/app/theme/app_theme.dart';
import 'package:manabi/app/theme/no_overscroll_scroll_behavior.dart';
import 'package:manabi/app/theme/tokens/app_color_tokens.dart';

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
            : BlocConsumer<AuthenticationCubit, AuthenticationState>(
                bloc: authenticationCubit,
                listenWhen: (before, after) =>
                    before.session != null &&
                    (after.session == null ||
                        after.status == AuthenticationStatus.error),
                listener: (context, state) {
                  if (state.session == null) {
                    Navigator.of(context).popUntil((route) => route.isFirst);
                    return;
                  }
                  final text = AppLocalizations.of(context)!;
                  showAppToast(
                    context,
                    text.networkUnavailable,
                    tone: UiFeedbackTone.warning,
                    actionLabel: text.offlineRetry,
                    onAction: authenticationCubit!.restoreSession,
                  );
                },
                buildWhen: (before, after) {
                  if (after.status == AuthenticationStatus.restoring) {
                    return before.status == AuthenticationStatus.initial;
                  }
                  return after.status != AuthenticationStatus.error ||
                      after.session == null;
                },
                builder: (context, authentication) =>
                    switch (authentication.status) {
                      AuthenticationStatus.initial ||
                      AuthenticationStatus.restoring => const StartupPage(),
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
                          exams: authentication.session!.role.canManageExams
                              ? dependencies?.examRepository
                              : null,
                        )..load(),
                        child: DashboardPage(
                          canManageExams:
                              authentication.session!.role.canManageExams,
                          examRepository:
                              authentication.session!.role.canManageExams
                              ? dependencies?.examRepository
                              : null,
                        ),
                      ),
                    },
              );
        return MaterialApp(
          builder: (context, navigator) => UiTheme(
            data: AppColorTokens.theme(
              settings.colorScheme,
              Theme.of(context).brightness,
            ),
            child: connectivityCubit == null
                ? navigator!
                : _ConnectivityAwareHome(child: navigator!),
          ),
          debugShowCheckedModeBanner: false,
          scrollBehavior: const NoOverscrollScrollBehavior(),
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

final class _ConnectivityAwareHome extends StatelessWidget {
  const _ConnectivityAwareHome({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ConnectivityCubit, ConnectivityState>(
      builder: (context, connectivity) {
        return Column(
          children: [
            if (connectivity.isDisconnected)
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.sizeOf(context).height * .32,
                ),
                child: const SingleChildScrollView(child: _OfflineBanner()),
              ),
            Expanded(key: const ValueKey('routes'), child: child),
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
          padding: const EdgeInsetsDirectional.fromSTEB(
            UiSpacing.sp4,
            UiSpacing.sp2,
            UiSpacing.sp2,
            UiSpacing.sp2,
          ),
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
              Flexible(
                fit: FlexFit.loose,
                child: AppAction(
                  variant: AppActionVariant.quiet,
                  onPressed: () => context.read<ConnectivityCubit>().check(),
                  label: text.offlineRetry,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

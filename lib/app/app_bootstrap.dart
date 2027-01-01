import 'package:ui_kit/ui_kit.dart';
import 'package:manabi/app/theme/tokens/app_color_tokens.dart';

import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:manabi/features/settings/cubit/settings_cubit.dart';
import 'package:manabi/core/connectivity/connectivity_cubit.dart';
import 'package:manabi/features/authentication/cubit/authentication_cubit.dart';
import 'package:manabi/features/exam_creation/data/exam_repository.dart';
import 'package:manabi/features/exam_creation/data/local_answer_key_repository.dart';
import 'package:manabi/features/exam_creation/data/local_file_storage_repository.dart';
import 'package:manabi/features/exam_participation/data/attempt_repository.dart';
import 'package:manabi/features/results/data/local_results_repository.dart';
import 'package:manabi/features/results/data/results_repository.dart';
import 'package:manabi/features/descriptive_participation/data/local_descriptive_repository.dart';
import 'package:manabi/features/descriptive_marking/data/descriptive_mark_repository.dart';
import 'package:manabi/features/subscription/data/local_subscription_repository.dart';
import 'package:manabi/app/app_dependencies.dart';
import 'package:manabi/features/settings/models/app_color_scheme.dart';
import 'package:manabi/features/settings/models/app_theme_mode.dart';
import 'package:manabi/app/app.dart';
import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/app/theme/app_theme.dart';
import 'package:manabi/app/theme/no_overscroll_scroll_behavior.dart';
import 'package:manabi/app/widgets/startup_page.dart';

final class AppBootstrap extends StatefulWidget {
  const AppBootstrap({
    required this.settingsCubit,
    required this.settingsReady,
    required this.authenticationCubit,
    required this.authenticationReady,
    required this.connectivityCubit,
    required this.remoteMode,
    required this.dependencies,
    super.key,
  });

  final SettingsCubit settingsCubit;
  final Future<void> settingsReady;
  final AuthenticationCubit authenticationCubit;
  final Future<void> authenticationReady;
  final ConnectivityCubit connectivityCubit;
  final bool remoteMode;
  final AppDependencies dependencies;

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

final class _AppBootstrapState extends State<AppBootstrap> {
  late final Future<void> _ready = _prepare();
  StreamSubscription<ConnectivityState>? _connectivitySubscription;
  ConnectivityStatus? _previousConnectivityStatus;
  bool _appStarted = false;
  bool _startQueued = false;

  @override
  void initState() {
    super.initState();
    _previousConnectivityStatus = widget.connectivityCubit.state.status;
    _connectivitySubscription = widget.connectivityCubit.stream.listen(
      _handleConnectivity,
    );
  }

  void _handleConnectivity(ConnectivityState state) {
    if (state.status == ConnectivityStatus.checking) return;
    final previous = _previousConnectivityStatus;
    _previousConnectivityStatus = state.status;
    if (previous == ConnectivityStatus.disconnected &&
        state.status == ConnectivityStatus.connected &&
        widget.authenticationCubit.state.status !=
            AuthenticationStatus.loading) {
      widget.authenticationCubit.restoreSession();
    }
  }

  void _queueAppStart() {
    if (_appStarted || _startQueued) return;
    _startQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() {
        _appStarted = true;
        _startQueued = false;
      });
    });
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    super.dispose();
  }

  Future<void> _prepare() async {
    try {
      await Future.wait([widget.settingsReady, widget.authenticationReady])
          .timeout(const Duration(seconds: 8));
    } on Object catch (error) {
      debugPrint('App bootstrap continued before settings finished: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      bloc: widget.settingsCubit,
      builder: (context, settings) =>
          BlocBuilder<ConnectivityCubit, ConnectivityState>(
            bloc: widget.connectivityCubit,
            builder: (context, connectivity) =>
                BlocBuilder<AuthenticationCubit, AuthenticationState>(
                  bloc: widget.authenticationCubit,
                  builder: (context, authentication) {
                    if (widget.remoteMode &&
                        !_appStarted &&
                        connectivity.status != ConnectivityStatus.connected) {
                      return _SplashMaterialApp(
                        locale: Locale(settings.locale.name),
                        colorScheme: settings.colorScheme,
                        themeMode: settings.themeMode,
                        offline: connectivity.isDisconnected,
                        onRetry: _retry,
                      );
                    }
                    return FutureBuilder<void>(
                      future: _ready,
                      builder: (context, snapshot) {
                        final isRestoring =
                            authentication.status ==
                                AuthenticationStatus.restoring ||
                            authentication.status ==
                                AuthenticationStatus.loading;
                        if (snapshot.connectionState != ConnectionState.done ||
                            (!_appStarted && isRestoring)) {
                          return _SplashMaterialApp(
                            locale: Locale(settings.locale.name),
                            colorScheme: settings.colorScheme,
                            themeMode: settings.themeMode,
                            onRetry: _retry,
                          );
                        }
                        if (!_appStarted) _queueAppStart();
                        return AppRepositories(
                          dependencies: widget.dependencies,
                          child: BlocProvider.value(
                            value: widget.settingsCubit,
                            child: BlocProvider.value(
                              value: widget.connectivityCubit,
                              child: BlocProvider.value(
                                value: widget.authenticationCubit,
                                child: AzmoonSazApp(
                                  authenticationCubit:
                                      widget.authenticationCubit,
                                  dependencies: widget.dependencies,
                                  connectivityCubit: widget.connectivityCubit,
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
          ),
    );
  }

  Future<void> _retry() async {
    await widget.connectivityCubit.check();
  }
}

final class _SplashMaterialApp extends StatelessWidget {
  final Locale locale;
  const _SplashMaterialApp({
    required this.locale,
    required this.colorScheme,
    required this.themeMode,
    required this.onRetry,
    this.offline = false,
  });

  final AppColorScheme colorScheme;
  final AppThemeMode themeMode;
  final Future<void> Function() onRetry;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      scrollBehavior: const NoOverscrollScrollBehavior(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      locale: locale,
      theme: AppTheme.light(colorScheme),
      darkTheme: AppTheme.dark(colorScheme),
      themeMode: switch (themeMode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      },
      builder: (context, child) => UiTheme(
        data: AppColorTokens.theme(colorScheme, Theme.of(context).brightness),
        child: child!,
      ),
      home: StartupPage(onRetry: offline ? onRetry : null),
    );
  }
}

final class AppRepositories extends StatelessWidget {
  const AppRepositories({
    super.key,
    required this.dependencies,
    required this.child,
  });
  final AppDependencies dependencies;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<ExamRepository>.value(
          value: dependencies.examRepository,
        ),
        RepositoryProvider<AnswerKeyRepository>.value(
          value: dependencies.answerKeyRepository,
        ),
        RepositoryProvider<FileStorageRepository>.value(
          value: dependencies.fileStorageRepository,
        ),
        RepositoryProvider<ObjectiveResultRepository>.value(
          value: dependencies.objectiveResults,
        ),
        RepositoryProvider<AttemptRepository>.value(
          value: dependencies.attemptRepository,
        ),
        RepositoryProvider<ResultsRepository>.value(
          value: dependencies.resultsRepository,
        ),
        RepositoryProvider<DescriptiveRepository>.value(
          value: dependencies.descriptiveRepository,
        ),
        RepositoryProvider<DescriptiveMarkRepository>.value(
          value: dependencies.descriptiveMarkRepository,
        ),
        RepositoryProvider<SubscriptionRepository>.value(
          value: dependencies.subscriptionRepository,
        ),
      ],
      child: child,
    );
  }
}

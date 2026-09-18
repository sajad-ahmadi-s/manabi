import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:azmoon_saz/features/settings/cubit/settings_cubit.dart';
import 'package:azmoon_saz/core/connectivity/connectivity_cubit.dart';
import 'package:azmoon_saz/features/authentication/cubit/authentication_cubit.dart';
import 'package:azmoon_saz/features/exam_creation/data/exam_repository.dart';
import 'package:azmoon_saz/features/exam_creation/data/local_answer_key_repository.dart';
import 'package:azmoon_saz/features/exam_creation/data/local_file_storage_repository.dart';
import 'package:azmoon_saz/features/exam_participation/data/attempt_repository.dart';
import 'package:azmoon_saz/features/results/data/results_repository.dart';
import 'package:azmoon_saz/features/descriptive_participation/data/local_descriptive_repository.dart';
import 'package:azmoon_saz/features/descriptive_marking/data/descriptive_mark_repository.dart';
import 'package:azmoon_saz/features/subscription/data/local_subscription_repository.dart';
import 'package:azmoon_saz/app/app_dependencies.dart';
import 'package:azmoon_saz/features/settings/models/app_color_scheme.dart';
import 'package:azmoon_saz/features/settings/models/app_theme_mode.dart';
import 'package:azmoon_saz/app/app.dart';
import 'package:azmoon_saz/app/l10n/app_localizations.dart';
import 'package:azmoon_saz/app/theme/app_theme.dart';
import 'package:azmoon_saz/app/theme/no_overscroll_scroll_behavior.dart';
import 'package:azmoon_saz/app/widgets/azmoon_saz_logo.dart';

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
    _connectivitySubscription = widget.connectivityCubit.stream.listen(
      _handleConnectivity,
    );
  }

  void _handleConnectivity(ConnectivityState state) {
    final previous = _previousConnectivityStatus;
    _previousConnectivityStatus = state.status;
    if (previous == ConnectivityStatus.disconnected &&
        state.status == ConnectivityStatus.connected) {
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
      await Future.wait([
        widget.settingsReady,
        widget.authenticationReady,
      ]).timeout(const Duration(seconds: 8));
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
                            colorScheme: settings.colorScheme,
                            themeMode: settings.themeMode,
                            onRetry: _retry,
                          );
                        }
                        if (!_appStarted) _queueAppStart();
                        return MultiRepositoryProvider(
                          providers: [
                            RepositoryProvider<ExamRepository>.value(
                              value: widget.dependencies.examRepository,
                            ),
                            RepositoryProvider<AnswerKeyRepository>.value(
                              value: widget.dependencies.answerKeyRepository,
                            ),
                            RepositoryProvider<FileStorageRepository>.value(
                              value: widget.dependencies.fileStorageRepository,
                            ),
                            RepositoryProvider<AttemptRepository>.value(
                              value: widget.dependencies.attemptRepository,
                            ),
                            RepositoryProvider<ResultsRepository>.value(
                              value: widget.dependencies.resultsRepository,
                            ),
                            RepositoryProvider<DescriptiveRepository>.value(
                              value: widget.dependencies.descriptiveRepository,
                            ),
                            RepositoryProvider<DescriptiveMarkRepository>.value(
                              value:
                                  widget.dependencies.descriptiveMarkRepository,
                            ),
                            RepositoryProvider<SubscriptionRepository>.value(
                              value: widget.dependencies.subscriptionRepository,
                            ),
                          ],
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
  const _SplashMaterialApp({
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
      locale: const Locale('fa'),
      theme: AppTheme.light(colorScheme),
      darkTheme: AppTheme.dark(colorScheme),
      themeMode: switch (themeMode) {
        AppThemeMode.system => ThemeMode.system,
        AppThemeMode.light => ThemeMode.light,
        AppThemeMode.dark => ThemeMode.dark,
      },
      home: _SplashPage(offline: offline, onRetry: onRetry),
    );
  }
}

final class _SplashPage extends StatelessWidget {
  const _SplashPage({required this.offline, required this.onRetry});

  final bool offline;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    final text = AppLocalizations.of(context)!;
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AzmoonSazLogo(size: 224),
              const SizedBox(height: 24),
              Text(
                text.appTitle,
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 10),
              Text(
                text.splashTagline,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              const SizedBox(height: 32),
              if (offline) ...[
                Text(
                  text.offlineSplashTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  text.offlineSplashDescription,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: onRetry,
                  icon: const Icon(Icons.refresh),
                  label: Text(text.offlineRetry),
                ),
              ] else
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(strokeWidth: 3),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

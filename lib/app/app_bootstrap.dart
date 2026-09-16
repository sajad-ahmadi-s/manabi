import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:azmoon_saz/features/settings/cubit/settings_cubit.dart';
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
    required this.dependencies,
    super.key,
  });

  final SettingsCubit settingsCubit;
  final Future<void> settingsReady;
  final AuthenticationCubit authenticationCubit;
  final Future<void> authenticationReady;
  final AppDependencies dependencies;

  @override
  State<AppBootstrap> createState() => _AppBootstrapState();
}

final class _AppBootstrapState extends State<AppBootstrap> {
  late final Future<void> _ready = _prepare();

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
      builder: (context, settings) => FutureBuilder<void>(
        future: _ready,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return _SplashMaterialApp(
              colorScheme: settings.colorScheme,
              themeMode: settings.themeMode,
            );
          }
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
                value: widget.dependencies.descriptiveMarkRepository,
              ),
              RepositoryProvider<SubscriptionRepository>.value(
                value: widget.dependencies.subscriptionRepository,
              ),
            ],
            child: BlocProvider.value(
              value: widget.settingsCubit,
              child: BlocProvider.value(
                value: widget.authenticationCubit,
                child: AzmoonSazApp(
                  authenticationCubit: widget.authenticationCubit,
                  dependencies: widget.dependencies,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

final class _SplashMaterialApp extends StatelessWidget {
  const _SplashMaterialApp({
    required this.colorScheme,
    required this.themeMode,
  });

  final AppColorScheme colorScheme;
  final AppThemeMode themeMode;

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
      home: const _SplashPage(),
    );
  }
}

final class _SplashPage extends StatelessWidget {
  const _SplashPage();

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

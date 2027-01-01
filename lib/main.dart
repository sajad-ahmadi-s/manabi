import 'package:manabi/app/theme/tokens/app_color_tokens.dart';
import 'package:manabi/app/widgets/azmoon_saz_logo.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:manabi/app/app.dart';
import 'package:manabi/features/demo/cubit/demo_cubit.dart';
import 'package:manabi/features/demo/data/demo_repository.dart';
import 'package:manabi/features/demo/data/demo_preferences.dart';
import 'package:manabi/features/demo/logic/classroom.dart';
import 'package:manabi/features/settings/models/app_locale.dart';
import 'package:manabi/features/authentication/data/authentication_repository.dart';
import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:manabi/app/app_dependencies.dart';
import 'package:manabi/app/app_bootstrap.dart';
import 'package:manabi/core/network/api_configuration.dart';
import 'package:manabi/features/settings/cubit/settings_cubit.dart';
import 'package:manabi/features/settings/data/settings_repository.dart';
import 'package:manabi/features/authentication/cubit/authentication_cubit.dart';
import 'package:manabi/core/connectivity/connectivity_cubit.dart';
import 'package:manabi/core/connectivity/connectivity_monitor.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = SharedPreferencesAsync();
  final demo = DemoCubit(DemoRepository(preferences));
  await demo.restore();
  runApp(
    BlocProvider.value(
      value: demo,
      child: SessionApp(preferences: preferences),
    ),
  );
}

final class SessionApp extends StatefulWidget {
  const SessionApp({super.key, required this.preferences});
  final SharedPreferencesAsync preferences;
  @override
  State<SessionApp> createState() => _SessionAppState();
}

final class _SessionAppState extends State<SessionApp> {
  // Keep browser credentials in the ordinary client when visiting the demo.
  // Neither this client nor connectivity checks start on a demo restart.
  late final configuration = ApiConfiguration.fromEnvironment();
  late final ordinary = AppDependencies.create(
    preferences: widget.preferences,
    apiConfiguration: configuration,
  );
  @override
  Widget build(BuildContext context) => BlocBuilder<DemoCubit, DemoState>(
    buildWhen: (a, b) => a.role != b.role || a.generation != b.generation,
    builder: (context, state) {
      final role = state.role;
      final store = role == null
          ? null
          : DemoPreferences(widget.preferences, state.generation);
      final dependencies = store == null
          ? ordinary
          : AppDependencies.demo(store);
      final settings = SharedPreferencesSettingsRepository(
        widget.preferences,
        defaultLocale: role == null ? AppLocale.fa : AppLocale.en,
      );
      return BlocProvider(
        key: ValueKey((role, state.generation)),
        create: (_) => SettingsCubit(settings)..load(),
        child: BlocBuilder<SettingsCubit, SettingsState>(
          buildWhen: (previous, current) =>
              previous.status == SettingsStatus.loading &&
              current.status != SettingsStatus.loading,
          builder: (context, settingsState) {
            if (settingsState.status == SettingsStatus.loading) {
              final theme = AppColorTokens.theme(
                settingsState.colorScheme,
                MediaQuery.platformBrightnessOf(context),
              );
              return ColoredBox(
                color: theme.colors.cream0,
                child: const Center(child: AzmoonSazLogo()),
              );
            }
            final settingsCubit = context.read<SettingsCubit>();
            if (store != null && role != null) {
              return AppRepositories(
                dependencies: dependencies,
                child: BlocProvider(
                  create: (_) => AuthenticationCubit.localDemo(
                    LocalAuthenticationRepository(store),
                    classroomSession(role),
                  ),
                  child: Builder(
                    builder: (context) => AzmoonSazApp(
                      authenticationCubit: context.read<AuthenticationCubit>(),
                      dependencies: dependencies,
                    ),
                  ),
                ),
              );
            }
            return _OrdinaryApp(
              settings: settingsCubit,
              dependencies: dependencies,
              configuration: configuration,
            );
          },
        ),
      );
    },
  );
}

final class _OrdinaryApp extends StatefulWidget {
  const _OrdinaryApp({
    required this.settings,
    required this.dependencies,
    required this.configuration,
  });
  final SettingsCubit settings;
  final AppDependencies dependencies;
  final ApiConfiguration configuration;
  @override
  State<_OrdinaryApp> createState() => _OrdinaryAppState();
}

final class _OrdinaryAppState extends State<_OrdinaryApp> {
  late final authentication = AuthenticationCubit(
    widget.dependencies.authenticationRepository,
  );
  late final ready = authentication.restoreSession();
  late final connectivity = ConnectivityCubit(
    ConnectivityMonitor(probeUri: widget.configuration.baseUri),
  )..check();
  @override
  void dispose() {
    authentication.close();
    connectivity.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AppBootstrap(
    settingsCubit: widget.settings,
    settingsReady: Future.value(),
    authenticationCubit: authentication,
    authenticationReady: ready,
    connectivityCubit: connectivity,
    remoteMode: widget.configuration.isRemoteEnabled,
    dependencies: widget.dependencies,
  );
}

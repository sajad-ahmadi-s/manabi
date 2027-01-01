import 'package:manabi/app/theme/app_theme.dart';
import 'package:manabi/app/theme/tokens/app_color_tokens.dart';
import 'package:manabi/features/settings/models/app_color_scheme.dart';

import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ui_kit/ui_kit.dart';

import 'package:manabi/app/app_bootstrap.dart';
import 'package:manabi/app/app_dependencies.dart';
import 'package:manabi/app/widgets/startup_page.dart';
import 'package:manabi/core/connectivity/connectivity_cubit.dart';
import 'package:manabi/core/connectivity/connectivity_monitor.dart';
import 'package:manabi/core/network/api_configuration.dart';
import 'package:manabi/features/authentication/cubit/authentication_cubit.dart';
import 'package:manabi/features/authentication/data/authentication_repository.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/authentication/models/auth_session.dart';
import 'package:manabi/features/authentication/view/authentication_page.dart';
import 'package:manabi/features/dashboard/view/dashboard_page.dart';
import 'package:manabi/features/demo/cubit/demo_cubit.dart';
import 'package:manabi/features/demo/data/demo_repository.dart';
import 'package:manabi/features/demo/logic/classroom.dart';
import 'package:manabi/features/settings/cubit/settings_cubit.dart';
import 'package:manabi/features/settings/data/settings_repository.dart';
import 'package:manabi/features/settings/models/app_locale.dart';

final class _Preferences extends Fake implements SharedPreferencesAsync {
  @override
  Future<String?> getString(String key) async => null;
}

final class _Connection extends Fake implements Connectivity {
  final events = StreamController<List<ConnectivityResult>>();
  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged => events.stream;
  @override
  Future<List<ConnectivityResult>> checkConnectivity() async => [
    ConnectivityResult.wifi,
  ];
}

final class _Sessions extends Fake implements AuthenticationRepository {
  AuthenticationFailure? failure;
  int restores = 0;
  @override
  Future<AuthSession?> restoreSession() async {
    restores++;
    if (failure case final error?) throw error;
    return classroomSession(AccountRole.student);
  }
}

void main() {
  late _Connection connection;
  late _Sessions sessions;
  late ConnectivityCubit connectivity;
  late AuthenticationCubit auth;
  late DemoCubit demo;
  late SettingsCubit settings;
  late Widget app;

  test('Material and kit agree for every saved palette and brightness', () {
    for (final scheme in AppColorScheme.values) {
      for (final material in [AppTheme.light(scheme), AppTheme.dark(scheme)]) {
        final colors = AppColorTokens.theme(scheme, material.brightness).colors;
        expect(material.colorScheme.primary, colors.primary);
        expect(material.scaffoldBackgroundColor, colors.cream0);
        expect(material.colorScheme.surface, colors.cream1);
        expect(
          ThemeData.estimateBrightnessForColor(colors.cream0),
          material.brightness,
        );
        final l = colors.primary.computeLuminance();
        final bg = material.colorScheme.onPrimary.computeLuminance();
        expect(
          (l > bg ? (l + .05) / (bg + .05) : (bg + .05) / (l + .05)),
          greaterThanOrEqualTo(4.5),
          reason: scheme.name,
        );
      }
    }
  });

  void prepare({AppLocale locale = AppLocale.en}) {
    final store = _Preferences();
    connection = _Connection();
    sessions = _Sessions();
    connectivity = ConnectivityCubit(
      ConnectivityMonitor(connectivity: connection),
    );
    auth = AuthenticationCubit(sessions);
    demo = DemoCubit(DemoRepository(store));
    settings = SettingsCubit(
      SharedPreferencesSettingsRepository(store),
      initialState: SettingsState(
        locale: locale,
        status: SettingsStatus.success,
      ),
    );
    app = BlocProvider.value(
      value: demo,
      child: AppBootstrap(
        settingsCubit: settings,
        settingsReady: Future.value(),
        authenticationCubit: auth,
        authenticationReady: auth.restoreSession(),
        connectivityCubit: connectivity,
        remoteMode: true,
        dependencies: AppDependencies.create(
          preferences: store,
          apiConfiguration: ApiConfiguration.fromEnvironment(),
        ),
      ),
    );
    addTearDown(connection.events.close);
    addTearDown(connectivity.close);
    addTearDown(auth.close);
    addTearDown(demo.close);
    addTearDown(settings.close);
  }

  testWidgets(
    'uses saved locale from first title and respects reduced motion',
    (tester) async {
      prepare();
      tester.binding.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(
        tester.binding.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      expect(find.text('Manabi'), findsOneWidget);
      expect(find.text('Loading…'), findsOneWidget);
      expect(find.byType(CircularProgressIndicator), findsNothing);
    },
  );

  for (final (locale, retry, demoLabel) in [
    (AppLocale.en, 'Retry', 'Try offline demo'),
    (AppLocale.fa, 'تلاش دوباره', 'ورود به دموی آفلاین'),
  ]) {
    testWidgets('offline actions stay reachable at large text $locale', (
      tester,
    ) async {
      prepare(locale: locale);
      tester.view.physicalSize = const Size(320, 480);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      connection.events.add([ConnectivityResult.none]);
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      expect(find.byType(StartupPage), findsOneWidget);
      for (final label in [retry, demoLabel]) {
        await tester.ensureVisible(find.text(label));
        await tester.pumpAndSettle();
        expect(find.text(label).hitTestable(), findsOneWidget);
      }
    });
  }
  testWidgets(
    'retry restores, reconnect retains routes and expiry clears them',
    (tester) async {
      prepare();
      connection.events.add([ConnectivityResult.none]);
      await tester.pumpWidget(app);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(sessions.restores, 2);
      final dashboard = tester.element(find.byType(DashboardPage));
      expect(UiTheme.of(dashboard).colors.cream0, const Color(0xFFF6F1E8));
      tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
      addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
      await tester.pumpAndSettle();
      expect(UiTheme.of(dashboard).colors.cream0, const Color(0xFF141414));
      Navigator.of(dashboard).push(
        MaterialPageRoute<void>(
          builder: (_) => const Scaffold(body: Text('in progress')),
        ),
      );
      await tester.pumpAndSettle();
      final route = tester.element(find.text('in progress'));
      for (final failure in [
        null,
        const AuthenticationRemoteFailure(),
        const SessionNotFoundFailure(),
      ]) {
        connection.events.add([ConnectivityResult.none]);
        await tester.pumpAndSettle();
        expect(find.text('You are offline.'), findsOneWidget);
        sessions.failure = failure;
        connection.events.add([ConnectivityResult.wifi]);
        await tester.pumpAndSettle();
        expect(find.text('You are offline.'), findsNothing);
        if (failure is! SessionNotFoundFailure) {
          expect(tester.element(find.text('in progress')), same(route));
          expect(dashboard.mounted, isTrue);
        }
      }
      expect(auth.state.session, isNull);
      expect(find.byType(AuthenticationPage), findsOneWidget);
      expect(find.text('in progress'), findsNothing);
    },
  );
}

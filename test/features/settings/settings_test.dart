import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:manabi/app/app.dart';
import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/app/widgets/app_color_scheme_preview.dart';
import 'package:manabi/features/settings/cubit/settings_cubit.dart';
import 'package:manabi/features/settings/data/settings_repository.dart';
import 'package:manabi/features/settings/models/app_color_scheme.dart';
import 'package:manabi/features/settings/models/app_locale.dart';
import 'package:manabi/features/settings/models/app_theme_mode.dart';
import 'package:manabi/features/settings/view/settings_page.dart';

void main() {
  testWidgets(
    'iPhone sheets cover the bottom inset and settings reverses in place',
    (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      addTearDown(() => debugDefaultTargetPlatformOverride = null);
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      tester.view.padding = const FakeViewPadding(top: 54, bottom: 34);
      addTearDown(tester.view.reset);
      final c = SettingsCubit(
        SharedPreferencesSettingsRepository(
          _Preferences(),
          defaultLocale: AppLocale.en,
        ),
      );
      addTearDown(c.close);
      await c.load();
      await tester.pumpWidget(
        BlocProvider.value(value: c, child: const AzmoonSazApp()),
      );
      await tester.pumpAndSettle();
      final gear = find.byTooltip('Settings');
      final origin = tester.getCenter(gear);
      await tester.tap(gear);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 145));
      expect(find.byType(RotationTransition), findsWidgets);
      await tester.pumpAndSettle();
      final close = find.byTooltip(
        MaterialLocalizations.of(tester.element(find.byType(SettingsPage)))
            .closeButtonTooltip,
      );
      expect(tester.getCenter(close), origin);
      for (final entry in [
        find.byType(UiSelectEntry).first,
        find.byType(UiSelectEntry).last,
      ]) {
        await tester.tap(entry);
        await tester.pumpAndSettle();
        final sheet = find.byType(UiBottomSheet);
        expect(tester.getBottomLeft(sheet).dy, 844);
        expect(MediaQuery.paddingOf(tester.element(sheet)).bottom, 34);
        await tester.binding.handlePopRoute();
        await tester.pumpAndSettle();
      }
      await tester.tap(close);
      await tester.pumpAndSettle();
      expect(gear, findsOneWidget);
      expect(find.byType(SettingsPage), findsNothing);
    },
  );

  test('fresh locale defaults, saved overrides and old color names survive restart', () async {
    final store = _Preferences();
    final ordinary = SharedPreferencesSettingsRepository(store);
    final demo = SharedPreferencesSettingsRepository(
      store,
      defaultLocale: AppLocale.en,
    );
    expect((await ordinary.read()).locale, AppLocale.fa);
    expect((await demo.read()).locale, AppLocale.en);
    await ordinary.saveLocale(AppLocale.fa);
    expect((await demo.read()).locale, AppLocale.fa);
    for (final (names, scheme) in [
      (['harbor', 'youngMale'], AppColorScheme.mist),
      (['prism', 'unisex'], AppColorScheme.lavender),
      (['blossom', 'youngFemale'], AppColorScheme.rose),
    ]) {
      for (final name in names) {
        store.values['settings.color_scheme'] = name;
        expect((await ordinary.read()).colorScheme, scheme);
      }
    }
    for (final scheme in AppColorScheme.values) {
      await ordinary.saveColorScheme(scheme);
      expect(
        (await SharedPreferencesSettingsRepository(store).read()).colorScheme,
        scheme,
      );
    }
  });
  test(
    'failed writes restore the last persisted settings and permit retry',
    () async {
      final store = _Preferences()
        ..failedWrites.addAll([
          'settings.locale',
          'settings.theme_mode',
          'settings.color_scheme',
        ]);
      final c = SettingsCubit(SharedPreferencesSettingsRepository(store));
      addTearDown(c.close);
      await c.load();
      await c.selectLocale(AppLocale.en);
      expect(c.state.locale, AppLocale.fa);
      await c.selectThemeMode(AppThemeMode.dark);
      expect(c.state.themeMode, AppThemeMode.system);
      await c.selectColorScheme(AppColorScheme.sand);
      expect(c.state.colorScheme, AppColorScheme.paper);
      expect(c.state.errorMessage, 'save');
      await c.selectThemeMode(AppThemeMode.dark);
      expect(c.state.errorMessage, isNull);
      final restarted = SettingsCubit(
        SharedPreferencesSettingsRepository(store),
      );
      addTearDown(restarted.close);
      await restarted.load();
      expect(restarted.state.themeMode, AppThemeMode.dark);
    },
  );
  testWidgets(
    'system appearance changes live and sheets update palette and RTL',
    (tester) async {
      final platform = tester.binding.platformDispatcher;
      addTearDown(platform.clearPlatformBrightnessTestValue);
      platform.platformBrightnessTestValue = Brightness.light;
      final store = _Preferences();
      final c = SettingsCubit(
        SharedPreferencesSettingsRepository(store, defaultLocale: AppLocale.en),
      );
      addTearDown(c.close);
      await c.load();
      await tester.pumpWidget(
        BlocProvider.value(value: c, child: const AzmoonSazApp()),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Settings'));
      await tester.pumpAndSettle();
      BuildContext page() => tester.element(find.byType(SettingsPage));
      expect(Theme.of(page()).brightness, Brightness.light);
      platform.platformBrightnessTestValue = Brightness.dark;
      await tester.pumpAndSettle();
      expect(Theme.of(page()).brightness, Brightness.dark);
      await tester.tap(find.text('Light'));
      await tester.pumpAndSettle();
      expect(Theme.of(page()).brightness, Brightness.light);
      await tester.tap(find.byType(UiSelectEntry).first);
      await tester.pumpAndSettle();
      expect(find.byType(AppColorSchemePreview), findsNWidgets(10));
      expect(
        tester.widget<UiBottomSheet>(find.byType(UiBottomSheet)).maxWidth,
        600,
      );
      await tester.tap(find.text('Mist'));
      await tester.pumpAndSettle();
      expect(c.state.colorScheme, AppColorScheme.mist);
      expect(find.byType(UiToastShell), findsOneWidget);
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      expect(find.byType(UiToastShell), findsNothing);
      await tester.tap(find.byType(UiSelectEntry).last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Persian'));
      await tester.pumpAndSettle();
      expect(Directionality.of(page()), TextDirection.rtl);
      expect(
        find.text(AppLocalizations.of(page())!.demoExamName),
        findsOneWidget,
      );
      final restarted = await SharedPreferencesSettingsRepository(store).read();
      expect(restarted.locale, AppLocale.fa);
      expect(restarted.colorScheme, AppColorScheme.mist);
      expect(restarted.themeMode, AppThemeMode.light);
    },
  );
}

final class _Preferences extends Fake implements SharedPreferencesAsync {
  final values = <String, String>{};
  final failedWrites = <String>{};
  @override
  Future<String?> getString(String key) async => values[key];
  @override
  Future<void> setString(String key, String value) async {
    if (failedWrites.remove(key)) throw StateError('write failed');
    values[key] = value;
  }
}

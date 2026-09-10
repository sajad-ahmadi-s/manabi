import 'package:azmoon_saz/app/app.dart';
import 'package:azmoon_saz/app/widgets/app_select.dart';
import 'package:azmoon_saz/features/settings/cubit/settings_cubit.dart';
import 'package:azmoon_saz/features/settings/data/settings_repository.dart';
import 'package:azmoon_saz/features/settings/models/app_locale.dart';
import 'package:azmoon_saz/features/settings/models/app_color_scheme.dart';
import 'package:azmoon_saz/features/settings/models/app_theme_mode.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('renders the Persian settings shell', (tester) async {
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => SettingsCubit(_MemorySettingsRepository()),
        child: const AzmoonSazApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('آزمون ساز'), findsOneWidget);
    expect(find.text('زبان'), findsOneWidget);
    expect(
      tester.getSize(find.byType(AppSelect<AppLocale>)).height,
      lessThanOrEqualTo(64),
    );
  });
}

final class _MemorySettingsRepository implements SettingsRepository {
  @override
  Future<SettingsSnapshot> read() => Future.value(
    const SettingsSnapshot(
      locale: AppLocale.fa,
      themeMode: AppThemeMode.system,
      colorScheme: AppColorScheme.paper,
    ),
  );

  @override
  Future<void> saveLocale(AppLocale locale) => Future.value();

  @override
  Future<void> saveThemeMode(AppThemeMode themeMode) => Future.value();

  @override
  Future<void> saveColorScheme(AppColorScheme colorScheme) => Future.value();
}

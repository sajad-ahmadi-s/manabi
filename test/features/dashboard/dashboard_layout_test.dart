import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:manabi/features/dashboard/data/dashboard_repository.dart';
import 'package:manabi/features/dashboard/view/dashboard_page.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  for (final locale in [const Locale('en'), const Locale('fa')]) {
    for (final width in [320.0, 390.0, 1000.0]) {
      testWidgets('dashboard fits ${locale.languageCode} at $width', (
        tester,
      ) async {
        tester.view.physicalSize = Size(width, 900);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final cubit = DashboardCubit(DemoDashboardRepository());
        addTearDown(cubit.close);
        await cubit.load();
        await tester.pumpWidget(
          UiTheme(
            data: const UiThemeData.paper(),
            child: MaterialApp(
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              home: BlocProvider.value(
                value: cubit,
                child: const DashboardPage(),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        final text = AppLocalizations.of(
          tester.element(find.byType(DashboardPage)),
        )!;
        expect(find.text(text.createExam), findsOneWidget);
        expect(find.text(text.totalExams), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}

import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/features/exam_creation/cubit/exam_creation_cubit.dart';
import 'package:manabi/features/exam_creation/data/exam_repository.dart';
import 'package:manabi/features/exam_creation/view/exam_schedule_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shamsi_date/shamsi_date.dart';
import 'package:ui_kit/ui_kit.dart';

void main() {
  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('accepts a Jalali date in ${locale.languageCode}', (
      tester,
    ) async {
      final cubit = ExamCreationCubit(_ExamRepository(), 'organizer');
      addTearDown(cubit.close);
      await tester.pumpWidget(
        UiTheme(
          data: const UiThemeData.paper(),
          child: MaterialApp(
            locale: locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            home: BlocProvider.value(
              value: cubit,
              child: const ExamSchedulePage(),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final context = tester.element(find.byType(ExamSchedulePage));
      final text = AppLocalizations.of(context)!;
      final original = cubit.state.opensAt;
      await tester.tap(find.text(text.examDate));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(CalendarDatePicker), findsOneWidget);
      final labels = MaterialLocalizations.of(context);
      await tester.tap(find.text(labels.cancelButtonLabel));
      await tester.pumpAndSettle();
      expect(cubit.state.opensAt, original);
      await tester.tap(find.text(text.examDate));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip(labels.inputDateModeButtonLabel));
      await tester.pumpAndSettle();
      final next = Jalali.now().addDays(5).formatter;
      await tester.enterText(
        find.byType(EditableText),
        '${next.yyyy}/${next.mm}/${next.dd}',
      );
      await tester.tap(find.text(labels.okButtonLabel));
      await tester.pumpAndSettle();
      expect(find.text('${next.dd} ${next.mN} ${next.yyyy}'), findsOneWidget);
      await tester.tap(find.text(text.examTime));
      await tester.pumpAndSettle();
      expect(find.byType(TimePickerDialog), findsOneWidget);
      await tester.tap(find.text(labels.cancelButtonLabel));
      await tester.pumpAndSettle();
      expect(cubit.state.opensAt, original);
      expect(find.text('${next.dd} ${next.mN} ${next.yyyy}'), findsOneWidget);
    });
  }
}

final class _ExamRepository extends Fake implements ExamRepository {}

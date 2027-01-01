import 'dart:typed_data';

import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/features/descriptive_marking/cubit/marking_cubit.dart';
import 'package:manabi/features/descriptive_marking/data/descriptive_mark_repository.dart';
import 'package:manabi/features/descriptive_marking/logic/mark_rules.dart';
import 'package:manabi/features/descriptive_marking/models/written_submission.dart';
import 'package:manabi/features/descriptive_marking/view/descriptive_marking_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

final class _Marks implements DescriptiveMarkRepository {
  bool fail = false;
  List<WrittenSubmission> items = const [];
  @override
  Future<List<WrittenSubmission>> list({
    required String examId,
    required String organizerId,
  }) async {
    expect(examId, 'exam');
    if (fail) throw StateError('offline');
    return items;
  }

  @override
  Future<Uint8List> downloadImage({
    required String attemptId,
    required String imageId,
  }) async {
    if (fail) throw StateError('unavailable');
    return Uint8List.fromList(imageId.codeUnits);
  }

  @override
  Future<WrittenSubmission> mark({
    required String examId,
    required String organizerId,
    required WrittenSubmission submission,
    required WrittenMark mark,
  }) async {
    if (fail) throw StateError('offline');
    return WrittenSubmission(
      id: submission.id,
      name: submission.name,
      images: submission.images,
      score: mark.score.toString(),
      feedback: mark.feedback,
    );
  }
}

void main() {
  test('localized marks respect precision and feedback limits', () {
    expect(validateMark('۱۹٫۷۵', 'م' * 4000).value?.score, 19.75);
    expect(validateMark('١٩٫٧٥١', '').issue, MarkIssue.invalidScore);
  });
  testWidgets('returning to a participant restores only their unsaved draft', (
    tester,
  ) async {
    final repo = _Marks()
      ..items = const [
        WrittenSubmission(id: 'a', name: 'First', images: []),
        WrittenSubmission(id: 'b', name: 'Second', images: []),
      ];
    final c = MarkingCubit(repo, organizerId: 'owner', examId: 'exam');
    addTearDown(c.close);
    await c.load();
    await _mount(tester, c);
    final fields = find.byType(EditableText);
    await tester.enterText(fields.first, '۱۷');
    await tester.enterText(fields.last, 'First draft');
    await c.select(c.state.items.last);
    await tester.pumpAndSettle();
    expect(find.text('First draft'), findsNothing);
    await tester.enterText(fields.last, 'Second draft');
    await c.select(c.state.items.first);
    await tester.pumpAndSettle();
    expect(find.text('۱۷'), findsOneWidget);
    expect(find.text('First draft'), findsOneWidget);
    expect(find.text('Second draft'), findsNothing);
    await c.save('۱۷', 'First draft');
    await tester.pumpAndSettle();
    expect(c.state.drafts.keys, ['b']);
    expect(c.state.drafts['b']?.feedback, 'Second draft');
  });
  test('zero and twenty are valid, missing, nonfinite and excess precision are rejected', () {
    for (final score in ['0', '20', '19.99']) {
      expect(validateMark(score, '').issue, isNull);
    }
    for (final score in ['', 'NaN', 'Infinity', '-1', '1.001', '20.01']) {
      expect(validateMark(score, '').issue, MarkIssue.invalidScore);
    }
    expect(validateMark('1', 'م' * 4001).issue, MarkIssue.feedbackTooLong);
  });
  test('each selection owns its image, saved mark and feedback', () async {
    final repo = _Marks()
      ..items = const [
        WrittenSubmission(id: 'a', name: 'A', images: ['1', '2']),
        WrittenSubmission(id: 'b', name: 'B', images: ['3']),
      ];
    final c = MarkingCubit(repo, organizerId: 'owner', examId: 'exam');
    addTearDown(c.close);
    await c.load();
    expect(c.state.image, '1'.codeUnits);
    repo.fail = true;
    await c.select(repo.items.first, 1);
    expect(c.state.issue, MarkIssue.image);
    expect(c.state.image, isNull);
    repo.fail = false;
    await c.select(repo.items.first, 1);
    expect(c.state.image, '2'.codeUnits);
    await c.save('0', ' note ');
    expect(c.state.event, MarkEvent.saved);
    await c.select(c.state.items.last);
    expect(c.state.image, '3'.codeUnits);
    expect(c.state.selected!.score, isNull);
    expect(c.state.event, isNull);
    await c.select(c.state.items.first);
    expect(double.parse(c.state.selected!.score!), 0);
    expect(c.state.selected!.feedback, 'note');
  });
  testWidgets(
    'a failed connected list offers retry, then a genuine empty state',
    (tester) async {
      final repo = _Marks()..fail = true;
      final c = MarkingCubit(repo, organizerId: 'owner', examId: 'exam');
      addTearDown(c.close);
      await c.load();
      await _mount(tester, c);
      expect(find.text('Sara Ahmadi'), findsNothing);
      expect(find.byType(UiSelect), findsNothing);
      repo.fail = false;
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(
        find.text('No completed written submissions yet.'),
        findsOneWidget,
      );
    },
  );
  testWidgets(
    'failed save keeps feedback for retry and switching participants resets both fields',
    (tester) async {
      final repo = _Marks()
        ..items = const [
          WrittenSubmission(id: 'a', name: 'First', images: []),
          WrittenSubmission(
            id: 'b',
            name: 'Second',
            images: [],
            score: '14.50',
            feedback: 'Second note',
          ),
        ];
      final c = MarkingCubit(repo, organizerId: 'owner', examId: 'exam');
      addTearDown(c.close);
      await c.load();
      await _mount(tester, c);
      final fields = find.byType(EditableText);
      await tester.enterText(fields.first, '18.25');
      await tester.enterText(fields.last, 'First note');
      repo.fail = true;
      await tester.ensureVisible(find.text('Save mark'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save mark'));
      await tester.pumpAndSettle();
      expect(find.text('First note'), findsOneWidget);
      repo.fail = false;
      await tester.ensureVisible(find.text('Try again'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Try again'));
      await tester.pumpAndSettle();
      expect(c.state.selected!.feedback, 'First note');
      await c.select(c.state.items.last);
      await tester.pumpAndSettle();
      expect(find.text('Second note'), findsOneWidget);
      expect(find.text('14.50'), findsOneWidget);
      expect(find.text('First note'), findsNothing);
    },
  );
}

Future<void> _mount(WidgetTester tester, MarkingCubit c) async {
  await tester.pumpWidget(
    UiTheme(
      data: const UiThemeData.paper(),
      child: MaterialApp(
        locale: const Locale('en'),
        supportedLocales: AppLocalizations.supportedLocales,
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        home: BlocProvider.value(
          value: c,
          child: const MarkingView(title: 'Written'),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

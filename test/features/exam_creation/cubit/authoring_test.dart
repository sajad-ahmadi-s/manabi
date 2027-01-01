import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:manabi/features/dashboard/cubit/dashboard_cubit.dart';
import 'package:manabi/features/dashboard/data/dashboard_repository.dart';
import 'package:manabi/features/dashboard/models/dashboard_exam.dart';
import 'package:manabi/features/exam_creation/cubit/exam_creation_cubit.dart';
import 'package:manabi/features/exam_creation/data/exam_repository.dart';
import 'package:manabi/features/exam_creation/data/local_exam_repository.dart';
import 'package:manabi/features/exam_creation/data/local_answer_key_repository.dart';
import 'package:manabi/features/exam_creation/data/local_file_storage_repository.dart';
import 'package:manabi/features/exam_creation/models/exam_creation_type.dart';
import 'package:manabi/features/exam_creation/models/exam_draft.dart';
import 'package:manabi/features/exam_creation/models/stored_file.dart';

void main() {
  test(
    'rejects oversized and invalid files without replacing the saved PDF',
    () async {
      final files = LocalFileStorageRepository(_Preferences());
      final saved = await files.storeBooklet(
        ownerId: 'owner',
        name: 'Exam.pdf',
        bytes: Uint8List.fromList('%PDF-1.7'.codeUnits),
      );
      await expectLater(
        files.storeBooklet(
          ownerId: 'owner',
          name: 'large.pdf',
          bytes: Uint8List(25 * 1024 * 1024 + 1),
        ),
        throwsA(isA<FileTooLargeFailure>()),
      );
      await expectLater(
        files.storeBooklet(
          ownerId: 'owner',
          name: 'bad.pdf',
          bytes: Uint8List(10),
        ),
        throwsA(isA<InvalidPdfFailure>()),
      );
      final file = await files.readForOwner(ownerId: 'owner', fileId: saved.id);
      expect(file?.name, 'Exam.pdf');
    },
  );
  for (final type in ExamCreationType.values) {
    test(
      'reopens ${type.name} with the original UTC window and scoring',
      () async {
        final prefs = _Preferences();
        final repo = LocalExamRepository(prefs);
        final keys = LocalAnswerKeyRepository(prefs);
        final start = DateTime(2032, 3, 20, 18, 30);
        final editor = ExamCreationCubit(repo, 'owner', keys: keys)
          ..setTitle('Test')
          ..setType(type)
          ..setQuestionCount('۳')
          ..setDuration('٣٠')
          ..setSchedule(start)
          ..setPracticeEnabled(true)
          ..setPracticeAttemptLimit('۲');
        addTearDown(editor.close);
        if (type == ExamCreationType.multipleChoice) {
          editor
            ..setNegativeMarkPreset('third')
            ..selectAnswer(1, 0)
            ..selectAnswer(3, 3);
        }
        await editor.saveDraft();
        expect(await repo.readForOwner('other'), isEmpty);
        final draft = (await repo.readForOwner('owner')).single;
        expect(draft.type, type);
        expect(draft.questionCount, 3);
        expect(draft.opensAt, start.toUtc());
        expect(draft.closesAt, start.toUtc().add(const Duration(minutes: 30)));
        expect(
          draft.practiceAttemptLimit,
          type == ExamCreationType.multipleChoice ? 2 : 0,
        );
        final reopened = ExamCreationCubit(
          repo,
          'owner',
          keys: keys,
          draft: draft,
        );
        addTearDown(reopened.close);
        await reopened.loadContent();
        if (type == ExamCreationType.descriptive) {
          expect(reopened.state.answers, isNull);
          return;
        }
        expect(draft.negativeMarkDenominator, 3);
        expect(reopened.state.answered, 2);
        await reopened.saveDraft();
        reopened.selectAnswer(1, 2);
        await reopened.saveDraft();
        Future<Map<int, int>> read() =>
            keys.read(ownerId: 'owner', examId: draft.id);
        expect(await read(), {1: 2, 3: 3});
        reopened.setQuestionCount('2');
        await expectLater(
          reopened.saveDraft(),
          throwsA(isA<InvalidExamDraftFailure>()),
        );
        expect(await read(), {1: 2, 3: 3});
        await reopened.saveDraft(confirmRemoval: true);
        expect(await read(), {1: 2});
        reopened.setType(ExamCreationType.descriptive);
        await expectLater(
          reopened.saveDraft(),
          throwsA(isA<InvalidExamDraftFailure>()),
        );
        expect(await read(), {1: 2});
        await reopened.saveDraft(confirmRemoval: true);
        expect(await read(), isEmpty);
      },
    );
  }
  test('failed replacement and rejected publication retain draft and prevent duplicate requests', () async {
    final repo = _Exams();
    final editor = ExamCreationCubit(repo, 'owner', files: _Files())
      ..setTitle('Draft')
      ..setBookletFileId('original')
      ..selectAnswer(1, 2);
    addTearDown(editor.close);
    await editor.saveDraft();
    await editor.uploadBooklet();
    expect(editor.state.bookletFileId, 'original');
    expect(editor.state.uploadError, 'file_too_large');
    final first = expectLater(
      editor.publish(),
      throwsA(isA<ExamUnavailableFailure>()),
    );
    await expectLater(
      editor.publish(),
      throwsA(isA<InvalidExamDraftFailure>()),
    );
    await first;
    expect(repo.calls, ['publish']);
    expect(editor.state.busy, false);
    expect(editor.state.answers, {1: 2});
    expect(editor.state.saveError, 'exam_unavailable');
    await editor.saveDraft();
    expect(editor.state.saveError, isNull);
  });
  test(
    'denied lifecycle requests release the lock and never cancel active exams',
    () async {
      final repo = _Exams();
      final dashboard = DashboardCubit(_Dashboard(), exams: repo);
      addTearDown(dashboard.close);
      const exam = DashboardExam(
        id: 'exam',
        ownerId: 'owner',
        title: 'Exam',
        status: DashboardExamStatus.scheduled,
        participantCount: 0,
        questionCount: 3,
        durationMinutes: 30,
      );
      await dashboard.changeLifecycle(
        exam.copyWith(status: DashboardExamStatus.active),
      );
      expect(repo.calls, isEmpty);
      await dashboard.changeLifecycle(exam);
      expect(dashboard.state.errorMessage, 'exam_unavailable');
      expect(dashboard.state.pendingExamId, isNull);
      await dashboard.changeLifecycle(
        exam.copyWith(status: DashboardExamStatus.closed),
      );
      expect(repo.calls, ['cancel', 'archive']);
      expect(dashboard.state.pendingExamId, isNull);
    },
  );
}

class _Preferences extends Fake implements SharedPreferencesAsync {
  final values = <String, String>{};
  @override
  Future<String?> getString(String key) async => values[key];
  @override
  Future<void> setString(String key, String value) async {
    values[key] = value;
  }
}

class _Dashboard extends Fake implements DashboardRepository {}

class _Exams extends Fake implements ExamRepository {
  final calls = <String>[];
  @override
  Future<ExamDraft> saveDraft(ExamDraft draft) async =>
      draft.copyWith(isPersisted: true);
  @override
  Future<ExamDraft> publish(ExamDraft draft) async {
    calls.add('publish');
    throw const ExamUnavailableFailure();
  }

  @override
  Future<void> cancel({required String ownerId, required String examId}) async {
    calls.add('cancel');
    throw const ExamUnavailableFailure();
  }

  @override
  Future<void> archive({
    required String ownerId,
    required String examId,
  }) async {
    calls.add('archive');
    throw const ExamUnavailableFailure();
  }
}

class _Files extends Fake implements FileStorageRepository {
  @override
  Future<StoredFile?> pickAndUploadPdf({
    required String ownerId,
    required String examId,
  }) async => throw const FileTooLargeFailure();
}

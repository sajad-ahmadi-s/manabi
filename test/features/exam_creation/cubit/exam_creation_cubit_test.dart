import 'package:manabi/features/exam_creation/cubit/exam_creation_cubit.dart';
import 'package:manabi/features/exam_creation/data/exam_repository.dart';
import 'package:manabi/features/exam_creation/models/exam_draft.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('persists a server draft before publishing it', () async {
    final repository = _ExamRepositoryStub();
    final cubit = ExamCreationCubit(repository, 'organizer-1');
    addTearDown(cubit.close);

    cubit
      ..setTitle('Physics final')
      ..setQuestionCount('25')
      ..setDuration('90');

    await cubit.saveDraft();
    await cubit.publish();

    expect(cubit.state.id, 'exam-1');
    expect(cubit.state.isPersisted, isTrue);
    expect(repository.savedDrafts, hasLength(2));
    expect(repository.publishedDraft?.id, 'exam-1');
    expect(repository.publishedDraft?.questionCount, 25);
  });
}

final class _ExamRepositoryStub implements ExamRepository {
  final List<ExamDraft> savedDrafts = [];
  ExamDraft? publishedDraft;

  @override
  Future<ExamDraft> publish(ExamDraft draft) async {
    publishedDraft = draft;
    return draft.copyWith(isPersisted: true, published: true);
  }

  @override
  Future<List<ExamDraft>> readForOwner(String ownerId) async => const [];

  @override
  Future<ExamDraft> saveDraft(ExamDraft draft) async {
    savedDrafts.add(draft);
    return draft.copyWith(id: 'exam-1', isPersisted: true);
  }

  @override
  Future<void> cancel({
    required String ownerId,
    required String examId,
  }) async {}

  @override
  Future<void> archive({
    required String ownerId,
    required String examId,
  }) async {}
}

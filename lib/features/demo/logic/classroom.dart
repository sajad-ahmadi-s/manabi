import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/authentication/models/auth_session.dart';
import 'package:manabi/features/exam_creation/models/exam_draft.dart';
import 'package:manabi/features/exam_creation/models/exam_creation_type.dart';
import 'package:manabi/features/exam_participation/models/participant_exam.dart';
import 'package:manabi/features/results/data/local_results_repository.dart';

const teacher = 'Rowan';
const learner = 'Mina';
const numbersCode = 'QUIZ3';
const tilesCode = 'TILES6';
const releasedId = 'past-numbers';
const draftId = 'draft-trails';

AuthSession classroomSession(AccountRole role) {
  final id = role == AccountRole.organizer ? teacher : learner;
  return AuthSession(
    userId: id,
    displayName: id,
    email: '$id@example.invalid',
    role: role,
    sessionToken: '',
  );
}

List<ExamDraft> classroomExams(DateTime now) {
  final opens = now.toUtc().add(const Duration(days: 1));
  return [
    for (final (id, title) in const [
      (numbersCode, 'Number trails'),
      (tilesCode, 'Six tiles'),
      (releasedId, 'Number trails • Review'),
      (draftId, 'Number trails • Draft'),
    ])
      ExamDraft(
        id: id,
        ownerId: teacher,
        title: title,
        type: id == tilesCode
            ? ExamCreationType.descriptive
            : ExamCreationType.multipleChoice,
        questionCount: id == tilesCode ? 1 : 3,
        durationMinutes: 30,
        opensAt: opens,
        closesAt: opens.add(const Duration(hours: 1)),
        published: id != draftId,
        bookletFileId: id == tilesCode ? 'tiles' : 'numbers',
      ),
  ];
}

ParticipantExam? classroomExam(List<ExamDraft> exams, String code) {
  final key = code.trim().toUpperCase();
  for (final exam in exams) {
    if (!exam.published ||
        exam.id == releasedId ||
        exam.id.toUpperCase() != key) {
      continue;
    }
    return ParticipantExam(
      id: exam.id,
      title: exam.title,
      code: exam.id,
      practiceEnabled: exam.practiceEnabled,
      practiceAttemptLimit: exam.practiceAttemptLimit,
      questionCount: exam.questionCount,
      durationSeconds: exam.durationMinutes * 60,
      isDescriptive: exam.type == ExamCreationType.descriptive,
      examOwnerId: exam.ownerId,
      bookletFileId: exam.bookletFileId,
    );
  }
  return null;
}

LocalExamResult writtenScore(String id, String student, double score) =>
    LocalExamResult(
      ownerId: student,
      examOwnerId: teacher,
      examId: id,
      correct: 0,
      wrong: 0,
      unanswered: 0,
      score: score,
      maxScore: 20,
      percentage: score * 5,
      released: false,
    );

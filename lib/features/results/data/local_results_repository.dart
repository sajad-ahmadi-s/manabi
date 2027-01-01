import 'package:dart_mappable/dart_mappable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'dart:typed_data';

import 'package:manabi/shared/local_answer_key.dart';
import 'package:manabi/features/results/logic/score_multiple_choice.dart';
import 'package:manabi/features/results/models/organizer_exam_results.dart';
import 'package:manabi/features/results/models/result_entry.dart';
import 'package:manabi/features/results/models/student_exam_result.dart';
import 'package:manabi/features/results/data/results_repository.dart';

part 'local_results_repository.mapper.dart';

@MappableClass()
final class LocalExamResult with LocalExamResultMappable {
  const LocalExamResult({
    required this.ownerId,
    required this.examOwnerId,
    required this.examId,
    required this.correct,
    required this.wrong,
    required this.unanswered,
    required this.score,
    required this.maxScore,
    required this.percentage,
    required this.released,
  });

  final String ownerId;
  final String examOwnerId;
  final String examId;
  final int correct;
  final int wrong;
  final int unanswered;
  final double score;
  final double maxScore;
  final double percentage;
  final bool released;
}

@MappableClass()
final class LocalExamResults with LocalExamResultsMappable {
  const LocalExamResults({this.results = const []});

  final List<LocalExamResult> results;
}

abstract interface class ObjectiveResultRepository {
  Future<void> ensureObjectiveResult({
    required String ownerId,
    required String examOwnerId,
    required String examId,
    required Map<int, int> answers,
    required int questionCount,
  });
}

final class LocalResultsRepository
    implements ResultsRepository, ObjectiveResultRepository {
  LocalResultsRepository(this._preferences);

  static const _resultsKey = 'local_results.records';
  final SharedPreferencesAsync _preferences;

  @override
  bool get isServerBacked => false;

  @override
  Future<Uint8List> exportForOrganizer({
    required String organizerId,
    required String examId,
    String format = 'csv',
  }) => Future.error(const ResultsUnavailableFailure());

  @override
  Future<void> ensureObjectiveResult({
    required String ownerId,
    required String examOwnerId,
    required String examId,
    required Map<int, int> answers,
    required int questionCount,
  }) async {
    // Reopening a submitted attempt must not reset an already released score.
    if (await readForOwner(ownerId: ownerId, examId: examId) != null) return;
    await saveObjectiveResult(
      ownerId: ownerId,
      examOwnerId: examOwnerId,
      examId: examId,
      answers: answers,
      questionCount: questionCount,
    );
  }

  Future<LocalExamResult> saveObjectiveResult({
    required String ownerId,
    required String examOwnerId,
    required String examId,
    required Map<int, int> answers,
    required int questionCount,
  }) async {
    final score = scoreMultipleChoice(
      answers: answers,
      answerKey: await _readAnswerKey(examOwnerId, examId, questionCount),
      questionCount: questionCount,
    );
    final result = LocalExamResult(
      ownerId: ownerId,
      examOwnerId: examOwnerId,
      examId: examId,
      correct: score.correct,
      wrong: score.wrong,
      unanswered: score.unanswered,
      score: score.score,
      maxScore: score.maxScore,
      percentage: score.percentage,
      released: false,
    );
    await saveResult(result);
    return result;
  }

  Future<void> saveResult(LocalExamResult result) async {
    final ownerId = result.ownerId;
    final examId = result.examId;
    final results = await _readResults();
    final index = results.indexWhere(
      (value) => value.ownerId == ownerId && value.examId == examId,
    );
    if (index == -1) {
      results.add(result);
    } else {
      results[index] = result;
    }
    await _preferences.setString(
      _resultsKey,
      LocalExamResults(results: results).toJson(),
    );
  }

  Future<LocalExamResult?> readForOwner({
    required String ownerId,
    required String examId,
  }) async {
    return (await _readResults())
        .where((value) => value.ownerId == ownerId && value.examId == examId)
        .firstOrNull;
  }

  Future<List<LocalExamResult>> readForExam({
    required String examOwnerId,
    required String examId,
  }) async {
    return (await _readResults())
        .where(
          (value) => value.examOwnerId == examOwnerId && value.examId == examId,
        )
        .toList();
  }

  Future<List<LocalExamResult>> finalizeAll({
    required String examOwnerId,
    required String examId,
  }) async {
    final results = await _readResults();
    final updated = <LocalExamResult>[];
    for (var index = 0; index < results.length; index++) {
      final current = results[index];
      if (current.examOwnerId != examOwnerId ||
          current.examId != examId ||
          current.released) {
        continue;
      }
      final released = _copyWithReleased(current);
      results[index] = released;
      updated.add(released);
    }
    if (updated.isNotEmpty) {
      await _preferences.setString(
        _resultsKey,
        LocalExamResults(results: results).toJson(),
      );
    }
    return updated;
  }

  Future<LocalExamResult?> finalize({
    required String examOwnerId,
    required String examId,
  }) async {
    final results = await _readResults();
    final index = results.indexWhere(
      (value) => value.examOwnerId == examOwnerId && value.examId == examId,
    );
    if (index == -1) return null;
    final current = results[index];
    final released = _copyWithReleased(current);
    results[index] = released;
    await _preferences.setString(
      _resultsKey,
      LocalExamResults(results: results).toJson(),
    );
    return released;
  }

  @override
  Future<OrganizerExamResults> readForOrganizer({
    required String organizerId,
    required String examId,
  }) async {
    final entries = await _entriesForExam(organizerId, examId);
    return OrganizerExamResults(
      examId: examId,
      examTitle: '',
      released:
          entries.isNotEmpty &&
          (await readForExam(
            examOwnerId: organizerId,
            examId: examId,
          )).every((result) => result.released),
      attempts: entries,
    );
  }

  @override
  Future<OrganizerExamResults> release({
    required String organizerId,
    required String examId,
  }) async {
    await finalizeAll(examOwnerId: organizerId, examId: examId);
    return readForOrganizer(organizerId: organizerId, examId: examId);
  }

  @override
  Future<StudentExamResult> readForStudent({
    required String studentId,
    required String examId,
    String? attemptId,
  }) async {
    final result = await readForOwner(ownerId: studentId, examId: examId);
    if (result == null) throw const ResultsUnavailableFailure();
    if (!result.released) return StudentExamResult.pending(examId: examId);
    final entries = await _entriesForExam(result.examOwnerId, examId);
    final entry = entries
        .where((entry) => entry.studentId == studentId)
        .firstOrNull;
    if (entry == null) throw const ResultsUnavailableFailure();
    return StudentExamResult.released(
      examId: examId,
      examTitle: '',
      finalizedAt: DateTime.now().toUtc(),
      result: entry,
    );
  }

  LocalExamResult _copyWithReleased(LocalExamResult current) => LocalExamResult(
    ownerId: current.ownerId,
    examOwnerId: current.examOwnerId,
    examId: current.examId,
    correct: current.correct,
    wrong: current.wrong,
    unanswered: current.unanswered,
    score: current.score,
    maxScore: current.maxScore,
    percentage: current.percentage,
    released: true,
  );

  Future<List<LocalExamResult>> _readResults() async {
    final raw = await _preferences.getString(_resultsKey);
    if (raw == null || raw.isEmpty) return [];
    return LocalExamResultsMapper.fromJson(raw).results;
  }

  Future<Map<int, int>> _readAnswerKey(
    String ownerId,
    String examId,
    int questionCount,
  ) async {
    final raw = await _preferences.getString('local_answer_keys.records');
    if (raw != null && raw.isNotEmpty) {
      final keys = LocalAnswerKeysMapper.fromJson(raw).keys;
      final key = keys
          .where((value) => value.ownerId == ownerId && value.examId == examId)
          .firstOrNull;
      if (key != null && key.answers.isNotEmpty) {
        return key.answers.map(
          (question, answer) => MapEntry(int.parse(question), answer),
        );
      }
    }
    return _demoAnswerKey(questionCount);
  }

  Map<int, int> _demoAnswerKey(int questionCount) => {
    for (var question = 1; question <= questionCount; question++) question: 0,
  };

  Future<List<ResultEntry>> _entriesForExam(
    String organizerId,
    String examId,
  ) async {
    final results = await readForExam(examOwnerId: organizerId, examId: examId);
    final ranked = [...results]
      ..sort((left, right) {
        final comparison = right.score.compareTo(left.score);
        return comparison != 0
            ? comparison
            : left.ownerId.compareTo(right.ownerId);
      });
    final ranks = <String, int>{};
    for (var index = 0; index < ranked.length; index++) {
      if (index == 0 || ranked[index].score != ranked[index - 1].score) {
        ranks[ranked[index].ownerId] = index + 1;
      } else {
        ranks[ranked[index].ownerId] = ranks[ranked[index - 1].ownerId]!;
      }
    }
    return ranked
        .map(
          (result) => ResultEntry(
            attemptId: '${result.examId}:${result.ownerId}',
            studentId: result.ownerId,
            studentDisplayName: result.ownerId,
            score: result.score,
            maxScore: result.maxScore,
            percentage: result.percentage,
            correctCount: result.correct,
            wrongCount: result.wrong,
            unansweredCount: result.unanswered,
            rank: ranks[result.ownerId]!,
          ),
        )
        .toList(growable: false);
  }
}

extension on Iterable<LocalExamResult> {
  LocalExamResult? get firstOrNull => isEmpty ? null : first;
}

extension on Iterable<LocalAnswerKey> {
  LocalAnswerKey? get firstOrNull => isEmpty ? null : first;
}

extension on Iterable<ResultEntry> {
  ResultEntry? get firstOrNull => isEmpty ? null : first;
}

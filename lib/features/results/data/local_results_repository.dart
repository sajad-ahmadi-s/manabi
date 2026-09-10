import 'package:dart_mappable/dart_mappable.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../shared/local_answer_key.dart';
import '../logic/score_multiple_choice.dart';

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

abstract interface class ResultsRepository {
  Future<LocalExamResult> saveObjectiveResult({
    required String ownerId,
    required String examOwnerId,
    required String examId,
    required Map<int, int> answers,
    required int questionCount,
  });
  Future<LocalExamResult?> readForOwner({
    required String ownerId,
    required String examId,
  });
  Future<List<LocalExamResult>> readForExam({
    required String examOwnerId,
    required String examId,
  });
  Future<LocalExamResult?> finalize({
    required String examOwnerId,
    required String examId,
  });
}

final class LocalResultsRepository implements ResultsRepository {
  LocalResultsRepository(this._preferences);

  static const _resultsKey = 'local_results.records';
  final SharedPreferencesAsync _preferences;

  @override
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
    return result;
  }

  @override
  Future<LocalExamResult?> readForOwner({
    required String ownerId,
    required String examId,
  }) async {
    return (await _readResults())
        .where((value) => value.ownerId == ownerId && value.examId == examId)
        .firstOrNull;
  }

  @override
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

  @override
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
}

extension on Iterable<LocalExamResult> {
  LocalExamResult? get firstOrNull => isEmpty ? null : first;
}

extension on Iterable<LocalAnswerKey> {
  LocalAnswerKey? get firstOrNull => isEmpty ? null : first;
}

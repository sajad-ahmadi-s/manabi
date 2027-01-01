import 'dart:convert';
import 'dart:typed_data';

import 'package:manabi/features/demo/logic/classroom.dart';
import 'package:manabi/features/descriptive_marking/data/descriptive_mark_repository.dart';
import 'package:manabi/features/descriptive_marking/data/local_descriptive_mark_repository.dart';
import 'package:manabi/features/descriptive_marking/logic/mark_rules.dart';
import 'package:manabi/features/descriptive_marking/models/written_submission.dart';
import 'package:manabi/features/descriptive_participation/data/local_descriptive_repository.dart';
import 'package:manabi/features/results/data/local_results_repository.dart';

final class DemoMarkRepository implements DescriptiveMarkRepository {
  DemoMarkRepository(this._answers, this._marks, this._results);
  final LocalDescriptiveRepository _answers;
  final LocalDescriptiveMarkRepository _marks;
  final LocalResultsRepository _results;

  @override
  Future<List<WrittenSubmission>> list({
    required String examId,
    required String organizerId,
  }) async {
    if (organizerId != teacher) throw MarkIssue.unavailable;
    final items = await _answers.submittedForExam(examId);
    final marks = await _marks.readMarks(organizerId, examId);
    return items
        .map((a) {
          final mark = marks
              .where((m) => m.participantId == a.ownerId)
              .firstOrNull;
          return WrittenSubmission(
            id: '$examId/${a.ownerId}',
            name: a.ownerId,
            images: List.unmodifiable(a.pages.map((p) => p.id)),
            score: mark?.score.toString(),
            feedback: mark?.feedback ?? '',
          );
        })
        .toList(growable: false);
  }

  @override
  Future<Uint8List> downloadImage({
    required String attemptId,
    required String imageId,
  }) async {
    final parts = attemptId.split('/');
    final attempt = await _answers.read(
      ownerId: parts.last,
      examId: parts.first,
    );
    if (!attempt.submitted) throw MarkIssue.image;
    return base64Decode(
      attempt.pages.singleWhere((p) => p.id == imageId).content,
    );
  }

  @override
  Future<WrittenSubmission> mark({
    required String examId,
    required String organizerId,
    required WrittenSubmission submission,
    required WrittenMark mark,
  }) async {
    final items = await list(examId: examId, organizerId: organizerId);
    final owner = items
        .singleWhere((a) => a.id == submission.id)
        .id
        .split('/')
        .last;
    final result = await _results.readForOwner(ownerId: owner, examId: examId);
    if (result?.released == true) throw MarkIssue.closed;
    await _marks.save(
      examId: examId,
      organizerId: organizerId,
      participantId: owner,
      score: mark.score,
      feedback: mark.feedback,
    );
    await _results.saveResult(writtenScore(examId, owner, mark.score));
    return (await list(
      examId: examId,
      organizerId: organizerId,
    )).singleWhere((a) => a.id == submission.id);
  }
}

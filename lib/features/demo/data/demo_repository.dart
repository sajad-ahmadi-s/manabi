import 'package:manabi/features/exam_creation/models/exam_draft.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:manabi/features/authentication/models/account_role.dart';
import 'package:manabi/features/demo/data/demo_preferences.dart';
import 'package:manabi/features/demo/logic/classroom.dart';
import 'package:manabi/features/exam_creation/data/local_exam_repository.dart';
import 'package:manabi/features/exam_creation/data/local_file_storage_repository.dart';
import 'package:manabi/features/exam_creation/data/local_answer_key_repository.dart';
import 'package:manabi/features/descriptive_participation/data/local_descriptive_repository.dart';
import 'package:manabi/features/results/data/local_results_repository.dart';

typedef DemoSession = ({AccountRole role, int generation});
Future<AnswerUpload> sampleDrawing() async => (
  name: 'six-tiles.png',
  mediaType: 'image/png',
  bytes: (await rootBundle.load('assets/demo/tiles.png')).buffer.asUint8List(),
);

final class DemoRepository {
  DemoRepository(this._preferences);
  final SharedPreferencesAsync _preferences;
  static const _version = 'demo.v1.generation';
  static const _role = 'demo.v1.role';

  Future<DemoSession?> restore() async {
    final role = await _preferences.getString(_role);
    if (role == null) return null;
    return enter(AccountRole.values.byName(role));
  }

  Future<DemoSession> enter(AccountRole role, {bool reset = false}) async {
    final current = await _preferences.getInt(_version);
    final generation = reset || current == null ? (current ?? 0) + 1 : current;
    if (generation != current) {
      final store = DemoPreferences(_preferences, generation);
      await store.clear();
      await _seed(store);
      await _preferences.setInt(_version, generation);
    }
    await _preferences.setString(_role, role.name);
    if (current != null && current != generation) {
      await DemoPreferences(_preferences, current).clear();
    }
    return (role: role, generation: generation);
  }

  Future<ExamDraft> draft(int generation, String id) async {
    final drafts = await LocalExamRepository(
      DemoPreferences(_preferences, generation),
    ).readForOwner(teacher);
    return drafts.singleWhere((d) => d.id == id && !d.published);
  }

  Future<void> exit() => _preferences.remove(_role);

  Future<void> _seed(DemoPreferences store) async {
    await store.setString('subscription.$teacher.plan', 'monthly');
    final files = LocalFileStorageRepository(store);
    for (final name in ['numbers', 'tiles']) {
      final bytes = await rootBundle.load('assets/demo/$name.pdf');
      await files.storeBooklet(
        ownerId: teacher,
        name: '$name.pdf',
        id: name,
        bytes: bytes.buffer.asUint8List(),
      );
    }
    final exams = LocalExamRepository(store);
    final keys = LocalAnswerKeyRepository(store);
    for (final exam in classroomExams(DateTime.now())) {
      await exams.saveDraft(exam);
      if (exam.id != tilesCode) {
        await keys.save(
          ownerId: teacher,
          examId: exam.id,
          answers: const {1: 1, 2: 2, 3: 0},
        );
      }
    }
    final answers = LocalDescriptiveRepository(store, files);
    final paper = await answers.read(ownerId: 'Kai', examId: tilesCode);
    await answers.add(paper, await sampleDrawing());
    await answers.submit(await answers.read(ownerId: 'Kai', examId: tilesCode));
    final results = LocalResultsRepository(store);
    await results.saveObjectiveResult(
      ownerId: learner,
      examOwnerId: teacher,
      examId: releasedId,
      answers: const {1: 1, 2: 2, 3: 3},
      questionCount: 3,
    );
    await results.saveObjectiveResult(
      ownerId: 'Kai',
      examOwnerId: teacher,
      examId: releasedId,
      answers: const {1: 1, 2: 2, 3: 0},
      questionCount: 3,
    );
    await results.finalizeAll(examOwnerId: teacher, examId: releasedId);
  }
}

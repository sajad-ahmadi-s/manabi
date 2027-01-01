import 'dart:typed_data';

import 'package:manabi/app/l10n/app_localizations.dart';
import 'package:manabi/features/descriptive_participation/cubit/written_cubit.dart';
import 'package:manabi/features/descriptive_participation/data/local_descriptive_repository.dart';
import 'package:manabi/features/descriptive_participation/logic/written_rules.dart';
import 'package:manabi/features/descriptive_participation/view/descriptive_participation_page.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_kit/ui_kit.dart';

final class _Pages implements DescriptiveRepository {
  @override
  Future<Uint8List> readPage(
    LocalDescriptiveAttempt attempt,
    LocalAnswerImage page,
  ) async => Uint8List.fromList([1, 2, 3]);
  final pages = <LocalAnswerImage>[];
  bool submitted = false;
  bool expired = false;
  bool fail = false;
  @override
  Future<LocalDescriptiveAttempt> read({
    required String ownerId,
    required String examId,
    String? attemptId,
  }) async {
    expect(examId, 'exam');
    expect(ownerId, 'student');
    if (attemptId != null) expect(attemptId, 'attempt');
    return LocalDescriptiveAttempt(
      ownerId: ownerId,
      examId: examId,
      attemptId: 'attempt',
      pages: List.unmodifiable(pages),
      submitted: submitted,
      expired: expired,
    );
  }

  @override
  Future<void> add(LocalDescriptiveAttempt attempt, AnswerUpload upload) async {
    pages.add(
      LocalAnswerImage(
        id: upload.name,
        name: upload.name,
        mimeType: upload.mediaType,
        sizeBytes: upload.bytes.length,
        content: '',
      ),
    );
    if (fail) throw StateError('response lost');
  }

  @override
  Future<void> removeImage(
    LocalDescriptiveAttempt attempt,
    String imageId,
  ) async {
    pages.removeWhere((e) => e.id == imageId);
  }

  @override
  Future<void> submit(LocalDescriptiveAttempt attempt) async {
    submitted = true;
  }

  @override
  Future<Uint8List?> booklet(
    LocalDescriptiveAttempt attempt, {
    String? fileId,
    String? examOwnerId,
  }) async => Uint8List.fromList('%PDF-'.codeUnits);
}

WrittenCubit _start(_Pages repo) => WrittenCubit(
  repo,
  () async => (
    name: 'page-${repo.pages.length}.jpg',
    mediaType: 'image/jpeg',
    bytes: Uint8List.fromList([255, 216, 255]),
  ),
  ownerId: 'student',
  examId: 'exam',
);
void main() {
  test('picker cancellation, page preview and expired attempts preserve page order', () async {
    final repo = _Pages();
    final c = _start(repo);
    addTearDown(c.close);
    await c.load();
    await c.add();
    await c.add();
    final restart = WrittenCubit(
      repo,
      () async => null,
      ownerId: 'student',
      examId: 'exam',
      attemptId: 'attempt',
    );
    addTearDown(restart.close);
    await restart.load();
    await restart.add();
    expect(restart.state.attempt!.pages.map((p) => p.name), [
      'page-0.jpg',
      'page-1.jpg',
    ]);
    await restart.previewPage('page-1.jpg');
    expect(restart.state.previewBytes, [1, 2, 3]);
    restart.closePreview();
    expect(restart.state.previewBytes, isNull);
    repo.expired = true;
    await restart.load();
    await restart.remove('page-1.jpg');
    await restart.submit();
    expect(restart.state.writable, false);
    expect(repo.pages, hasLength(2));
    expect(repo.submitted, false);
  });
  test('enforces page, file and aggregate limits and detects signatures', () {
    expect(checkPage([], maxPageBytes), isNull);
    expect(checkPage([], maxPageBytes + 1), WrittenIssue.tooLarge);
    expect(checkPage(List.filled(20, 1), 1), WrittenIssue.limit);
    expect(checkPage(List.filled(10, maxPageBytes), 1), WrittenIssue.limit);
    expect(answerMediaType(Uint8List(80)), isNull);
    expect(answerMediaType(Uint8List.fromList([255, 216, 255])), 'image/jpeg');
    expect(
      answerMediaType(Uint8List.fromList('RIFF1234WEBP'.codeUnits)),
      'image/webp',
    );
    expect(
      answerMediaType(Uint8List.fromList([137, 80, 78, 71, 13, 10, 26, 10])),
      'image/png',
    );
  });
  test('projects the deadline from the server clock', () {
    final server = DateTime.utc(2030);
    final device = DateTime.utc(2025);
    expect(
      localWrittenDeadline(
        server.add(const Duration(seconds: 10)),
        server,
        device,
      ),
      device.add(const Duration(seconds: 10)),
    );
  });
  test('lost upload response requires reconciliation and never duplicates the page', () async {
    final repo = _Pages();
    final c = _start(repo);
    await c.load();
    await c.submit();
    expect(repo.submitted, false);
    await c.openBooklet();
    expect(c.state.booklet, isNotEmpty);
    c.closeBooklet();
    await c.add();
    repo.fail = true;
    await c.add();
    expect(c.state.status, WrittenStatus.error);
    await c.add();
    expect(repo.pages.length, 2);
    await c.load();
    expect(c.state.attempt!.pages.length, 2);
    await c.remove('page-0.jpg');
    await c.close();
    final restarted = _start(repo);
    await restarted.load();
    expect(restarted.state.attempt!.pages.single.id, 'page-1.jpg');
    await restarted.submit();
    await restarted.remove('page-1.jpg');
    await restarted.add();
    expect(restarted.state.writable, false);
    expect(repo.pages.length, 1);
    await restarted.close();
  });
  testWidgets('shows real filenames, and no edits after final submission', (
    tester,
  ) async {
    final repo = _Pages();
    final c = _start(repo);
    addTearDown(c.close);
    await c.load();
    await c.add();
    await tester.pumpWidget(
      UiTheme(
        data: const UiThemeData.paper(),
        child: MaterialApp(
          locale: const Locale('en'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: BlocProvider.value(value: c, child: const WrittenExamView()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('page-0.jpg'), findsOneWidget);
    await tester.ensureVisible(find.text('Submit answers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit answers'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Confirm'));
    await tester.pumpAndSettle();
    expect(
      find.text('Your descriptive answers were submitted.'),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.delete_outline), findsNothing);
    expect(find.text('Submit answers'), findsNothing);
  });
}

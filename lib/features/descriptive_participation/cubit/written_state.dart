part of 'written_cubit.dart';

enum WrittenStatus { initial, loading, success, error }

@MappableClass(generateMethods: GenerateMethods.copy | GenerateMethods.equals)
final class WrittenState with WrittenStateMappable {
  const WrittenState({
    this.status = WrittenStatus.initial,
    this.attempt,
    this.localDeadline,
    this.issue,
    this.booklet,
    this.bookletIssue,
    this.previewId,
    this.previewBytes,
    this.previewFailed = false,
    this.open = false,
    this.loadingBooklet = false,
  });
  final WrittenStatus status;
  final LocalDescriptiveAttempt? attempt;
  final DateTime? localDeadline;
  final WrittenIssue? issue;
  final Uint8List? booklet;
  final BookletIssue? bookletIssue;
  final String? previewId;
  final Uint8List? previewBytes;
  final bool previewFailed;
  final bool open;
  final bool loadingBooklet;
  bool get writable =>
      status == WrittenStatus.success &&
      attempt != null &&
      !attempt!.expired &&
      !attempt!.submitted;
}

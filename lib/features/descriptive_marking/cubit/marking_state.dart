part of 'marking_cubit.dart';

enum MarkingStatus { initial, loading, success, error }

enum MarkEvent { saved }

@MappableClass(generateMethods: GenerateMethods.copy | GenerateMethods.equals)
final class MarkingState with MarkingStateMappable {
  const MarkingState({
    this.status = MarkingStatus.initial,
    this.items = const [],
    this.selected,
    this.page = 0,
    this.image,
    this.issue,
    this.event,
    this.drafts = const {},
    this.locked = false,
  });
  final MarkingStatus status;
  final List<WrittenSubmission> items;
  final WrittenSubmission? selected;
  final int page;
  final Uint8List? image;
  final MarkIssue? issue;
  final MarkEvent? event;
  final Map<String, MarkDraft> drafts;
  final bool locked;
  bool get busy => status == MarkingStatus.loading;
}

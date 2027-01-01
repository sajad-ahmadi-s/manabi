enum MarkIssue { invalidScore, feedbackTooLong, unavailable, image, closed }

typedef MarkDraft = ({String score, String feedback});

typedef WrittenMark = ({double score, String feedback});

({WrittenMark? value, MarkIssue? issue}) validateMark(
  String raw,
  String feedback,
) {
  final text = raw.trim().replaceAll('٫', '.').replaceAllMapped(
    RegExp('[۰-۹٠-٩]'),
    (m) {
      final digit = m.group(0)!.codeUnitAt(0);
      return (digit - (digit >= 0x06f0 ? 0x06f0 : 0x0660)).toString();
    },
  );
  final score = double.tryParse(text);
  if (score == null ||
      !score.isFinite ||
      score < 0 ||
      score > 20 ||
      !RegExp(r'^(?:[0-9]+(?:\.[0-9]{1,2})?|\.[0-9]{1,2})$').hasMatch(text)) {
    return (value: null, issue: MarkIssue.invalidScore);
  }
  final note = feedback.trim();
  if (note.runes.length > 4000) {
    return (value: null, issue: MarkIssue.feedbackTooLong);
  }
  return (value: (score: score, feedback: note), issue: null);
}

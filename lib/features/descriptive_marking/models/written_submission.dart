final class WrittenSubmission {
  const WrittenSubmission({
    required this.id,
    required this.name,
    required this.images,
    this.score,
    this.feedback = '',
    this.sampleNumber,
  });
  final String id;
  final String name;
  final List<String> images;
  final String? score;
  final String feedback;
  final int? sampleNumber;
}

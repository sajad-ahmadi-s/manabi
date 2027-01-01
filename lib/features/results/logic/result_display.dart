const resultFormats = ['csv', 'xlsx', 'pdf'];
String exportName(String examId, String format) =>
    'exam-results-${examId.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_')}.$format';

String scoreLabel(double score, double maximum) {
  final denominator = maximum
      .toStringAsFixed(8)
      .replaceFirst(RegExp(r'\.?0+$'), '');
  return '${score.toStringAsFixed(2)}/$denominator';
}

int scoreStars(double score, double maximum) =>
    maximum <= 0 ? 0 : ((score / maximum).clamp(0.0, 1.0) * 5).round();

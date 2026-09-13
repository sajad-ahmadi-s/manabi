import 'package:azmoon_saz/features/exam_participation/logic/normalize_exam_code.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('normalizeExamCode trims a usable code', () {
    expect(normalizeExamCode('  math-final-2026  '), 'math-final-2026');
  });

  test('normalizeExamCode rejects blank input', () {
    expect(normalizeExamCode('  \n\t '), isNull);
  });
}

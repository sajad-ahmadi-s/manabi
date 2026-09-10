import 'package:azmoon_saz/features/exam_creation/logic/parse_exam_number.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses Persian and Arabic-Indic digits', () {
    expect(parseExamNumber('۵'), 5);
    expect(parseExamNumber('١٠'), 10);
  });
}

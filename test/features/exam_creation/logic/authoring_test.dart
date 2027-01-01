import 'package:flutter_test/flutter_test.dart';
import 'package:manabi/features/exam_creation/logic/authoring.dart';

void main() {
  test('scoring presets round trip', () {
    for (final name in ['none', 'quarter', 'third', 'half']) {
      final (numerator, denominator) = negativeMarkPreset(name);
      expect(negativeMarkPresetName(numerator, denominator), name);
    }
    expect(negativeMarkPreset('unknown'), (0, 1));
  });

  test('negative marks are bounded', () {
    expect(boundedNegativeMark('invalid'), 0);
    expect(boundedNegativeMark('-2'), 0);
    expect(boundedNegativeMark('101'), 100);
  });
}

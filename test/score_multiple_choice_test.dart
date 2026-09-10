import 'package:azmoon_saz/features/results/logic/score_multiple_choice.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('counts correct, wrong, and unanswered answers', () {
    final result = scoreMultipleChoice(
      answers: const {1: 0, 2: 1, 4: 3},
      answerKey: const {1: 0, 2: 2, 3: 1, 4: 3},
      questionCount: 4,
    );

    expect(result.correct, 2);
    expect(result.wrong, 1);
    expect(result.unanswered, 1);
    expect(result.score, 2);
    expect(result.percentage, 50);
  });

  test('negative marking is explicit and configurable', () {
    final result = scoreMultipleChoice(
      answers: const {1: 2},
      answerKey: const {1: 0},
      questionCount: 1,
      negativeMarkPerWrong: .25,
    );

    expect(result.score, -.25);
  });
}

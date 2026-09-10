final class MultipleChoiceScore {
  const MultipleChoiceScore({
    required this.correct,
    required this.wrong,
    required this.unanswered,
    required this.score,
    required this.maxScore,
  });

  final int correct;
  final int wrong;
  final int unanswered;
  final double score;
  final double maxScore;

  double get percentage => maxScore == 0 ? 0 : score / maxScore * 100;
}

MultipleChoiceScore scoreMultipleChoice({
  required Map<int, int> answers,
  required Map<int, int> answerKey,
  required int questionCount,
  double negativeMarkPerWrong = 0,
}) {
  var correct = 0;
  var wrong = 0;
  var unanswered = 0;
  for (var question = 1; question <= questionCount; question++) {
    final answer = answers[question];
    if (answer == null) {
      unanswered++;
    } else if (answerKey[question] == answer) {
      correct++;
    } else {
      wrong++;
    }
  }
  final score = correct - wrong * negativeMarkPerWrong;
  return MultipleChoiceScore(
    correct: correct,
    wrong: wrong,
    unanswered: unanswered,
    score: score,
    maxScore: questionCount.toDouble(),
  );
}

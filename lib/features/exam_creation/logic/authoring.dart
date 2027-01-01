bool validTitle(String value) =>
    value.trim().isNotEmpty && value.trim().runes.length <= 200;
bool validCount(int count) => count > 0 && count <= 1000;
bool validDuration(int minutes) => minutes > 0 && minutes <= 2147483647 ~/ 60;

DateTime minimumClosing(DateTime opens, int minutes) =>
    opens.toUtc().add(Duration(minutes: validDuration(minutes) ? minutes : 0));

DateTime closingForDuration(DateTime opens, DateTime closes, int minutes) {
  final minimum = minimumClosing(opens, minutes);
  return closes.isBefore(minimum) ? minimum : closes;
}

Map<int, int> relevantAnswers(Map<int, int> answers, int count) =>
    Map.unmodifiable({
      for (final e in answers.entries)
        if (e.key >= 1 && e.key <= count && e.value >= 0 && e.value < 4)
          e.key: e.value,
    });

(int, int) negativeMarkPreset(String value) => switch (value) {
  'quarter' => (1, 4),
  'third' => (1, 3),
  'half' => (1, 2),
  _ => (0, 1),
};

String negativeMarkPresetName(int numerator, int denominator) =>
    switch ((numerator, denominator)) {
      (1, 4) => 'quarter',
      (1, 3) => 'third',
      (1, 2) => 'half',
      _ => 'none',
    };

int boundedNegativeMark(String value) =>
    (int.tryParse(value) ?? 0).clamp(0, 100);

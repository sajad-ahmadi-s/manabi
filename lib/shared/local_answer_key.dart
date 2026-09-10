import 'package:dart_mappable/dart_mappable.dart';

part 'local_answer_key.mapper.dart';

@MappableClass()
final class LocalAnswerKey with LocalAnswerKeyMappable {
  const LocalAnswerKey({
    required this.ownerId,
    required this.examId,
    required this.answers,
  });

  final String ownerId;
  final String examId;
  final Map<String, int> answers;
}

@MappableClass()
final class LocalAnswerKeys with LocalAnswerKeysMappable {
  const LocalAnswerKeys({this.keys = const []});

  final List<LocalAnswerKey> keys;
}

import 'package:shared_preferences/shared_preferences.dart';

import 'package:azmoon_saz/shared/local_answer_key.dart';

sealed class AnswerKeyFailure implements Exception {
  const AnswerKeyFailure(this.code);

  final String code;
}

final class AnswerKeyRemoteFailure extends AnswerKeyFailure {
  const AnswerKeyRemoteFailure() : super('answer_key_remote_failure');
}

abstract interface class AnswerKeyRepository {
  Future<void> save({
    required String ownerId,
    required String examId,
    required Map<int, int> answers,
  });
  Future<Map<int, int>> read({required String ownerId, required String examId});
}

final class LocalAnswerKeyRepository implements AnswerKeyRepository {
  LocalAnswerKeyRepository(this._preferences);

  static const _key = 'local_answer_keys.records';
  final SharedPreferencesAsync _preferences;

  @override
  Future<void> save({
    required String ownerId,
    required String examId,
    required Map<int, int> answers,
  }) async {
    final keys = await _readKeys();
    final value = LocalAnswerKey(
      ownerId: ownerId,
      examId: examId,
      answers: answers.map((key, value) => MapEntry('$key', value)),
    );
    final index = keys.indexWhere(
      (item) => item.ownerId == ownerId && item.examId == examId,
    );
    if (index == -1) {
      keys.add(value);
    } else {
      keys[index] = value;
    }
    await _preferences.setString(_key, LocalAnswerKeys(keys: keys).toJson());
  }

  @override
  Future<Map<int, int>> read({
    required String ownerId,
    required String examId,
  }) async {
    final key = (await _readKeys())
        .where((item) => item.ownerId == ownerId && item.examId == examId)
        .firstOrNull;
    return key?.answers.map((key, value) => MapEntry(int.parse(key), value)) ??
        const {};
  }

  Future<List<LocalAnswerKey>> _readKeys() async {
    final raw = await _preferences.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    return LocalAnswerKeysMapper.fromJson(raw).keys;
  }
}

extension on Iterable<LocalAnswerKey> {
  LocalAnswerKey? get firstOrNull => isEmpty ? null : first;
}

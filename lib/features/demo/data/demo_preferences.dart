import 'package:shared_preferences/shared_preferences.dart';

/// Adapts every preferences operation to one disposable classroom.
final class DemoPreferences implements SharedPreferencesAsync {
  DemoPreferences(this._store, int generation)
    : _prefix = 'demo.v1.class.$generation.';
  final SharedPreferencesAsync _store;
  final String _prefix;
  @override
  Future<String?> getString(String key) => _store.getString('$_prefix$key');
  @override
  Future<void> setString(String key, String value) =>
      _store.setString('$_prefix$key', value);
  @override
  Future<int?> getInt(String key) => _store.getInt('$_prefix$key');
  @override
  Future<void> setInt(String key, int value) =>
      _store.setInt('$_prefix$key', value);
  @override
  Future<double?> getDouble(String key) => _store.getDouble('$_prefix$key');
  @override
  Future<void> setDouble(String key, double value) =>
      _store.setDouble('$_prefix$key', value);
  @override
  Future<bool?> getBool(String key) => _store.getBool('$_prefix$key');
  @override
  Future<void> setBool(String key, bool value) =>
      _store.setBool('$_prefix$key', value);
  @override
  Future<List<String>?> getStringList(String key) =>
      _store.getStringList('$_prefix$key');
  @override
  Future<void> setStringList(String key, List<String> value) =>
      _store.setStringList('$_prefix$key', value);
  @override
  Future<bool> containsKey(String key) => _store.containsKey('$_prefix$key');
  @override
  Future<void> remove(String key) => _store.remove('$_prefix$key');
  @override
  Future<Set<String>> getKeys({Set<String>? allowList}) async {
    final keys = await _store.getKeys();
    return {
      for (final key in keys)
        if (key.startsWith(_prefix)) key.substring(_prefix.length),
    }.where((key) => allowList == null || allowList.contains(key)).toSet();
  }

  @override
  Future<Map<String, Object?>> getAll({Set<String>? allowList}) async {
    final keys = await getKeys(allowList: allowList);
    if (keys.isEmpty) return {};
    final values = await _store.getAll(
      allowList: {for (final key in keys) '$_prefix$key'},
    );
    return {for (final key in keys) key: values['$_prefix$key']};
  }

  @override
  Future<void> clear({Set<String>? allowList}) async {
    for (final key in await getKeys(allowList: allowList)) {
      await remove(key);
    }
  }
}

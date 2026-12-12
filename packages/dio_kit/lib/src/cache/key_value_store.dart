/// Minimal text storage the cache needs. Back it with Hive, SharedPreferences, a file, anything.
///
/// WHY an interface: this package stays pure Dart, so the app plugs its own storage in one small class.
abstract interface class KeyValueStore {
  /// The text saved under [key], or `null`.
  Future<String?> read(String key);

  /// Saves [value] under [key].
  Future<void> write(String key, String value);

  /// Removes [key].
  Future<void> delete(String key);

  /// Removes every key that starts with [prefix] (for example everything of one user on sign-out).
  Future<void> deletePrefix(String prefix);
}

/// A [KeyValueStore] in memory. For tests, or for data that may vanish with the process.
class MemoryKeyValueStore implements KeyValueStore {
  final Map<String, String> _data = {};

  @override
  Future<String?> read(String key) async => _data[key];

  @override
  Future<void> write(String key, String value) async => _data[key] = value;

  @override
  Future<void> delete(String key) async => _data.remove(key);

  @override
  Future<void> deletePrefix(String prefix) async => _data.removeWhere((key, _) => key.startsWith(prefix));

  /// Number of stored entries.
  int get length => _data.length;
}

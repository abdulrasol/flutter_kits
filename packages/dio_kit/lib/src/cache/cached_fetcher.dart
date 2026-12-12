import 'dart:async';
import 'dart:convert';

import 'key_value_store.dart';

/// One value delivered by [CachedFetcher.watch].
class CacheResult<T> {
  /// Creates a result.
  const CacheResult(this.value, {required this.fromCache, required this.stale});

  /// The decoded value.
  final T value;

  /// `true` when it came from storage, `false` when it was just fetched.
  final bool fromCache;

  /// `true` when it came from storage but is older than the allowed age (a refresh is running).
  final bool stale;
}

/// Stale-while-revalidate on top of a [KeyValueStore]: show what is saved at once, refresh in the background.
///
/// Only JSON-encodable data is stored (maps, lists, text, numbers). Decode into models in [watch]'s `decode`.
class CachedFetcher {
  /// Creates a fetcher. [now] can be replaced in tests.
  CachedFetcher(this.store, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  /// Where entries are saved.
  final KeyValueStore store;

  final DateTime Function() _now;

  /// Emits, in order:
  /// 1. the saved value, if there is one (`fromCache: true`, `stale` when older than [maxAge]);
  /// 2. a fresh value, when the saved one is missing or stale and [fetch] succeeds.
  ///
  /// A failed [fetch] is an error on the stream ONLY when nothing was emitted before (a screen that already
  /// shows cached data should not be replaced by an error). A saved entry that cannot be read counts as missing.
  Stream<CacheResult<T>> watch<T>({
    required String key,
    required Duration maxAge,
    required Future<Object?> Function() fetch,
    required T Function(Object? json) decode,
  }) async* {
    var emitted = false;
    final cached = await _readEntry(key);
    if (cached != null) {
      try {
        final age = _now().difference(cached.savedAt);
        final stale = age > maxAge;
        yield CacheResult<T>(decode(cached.data), fromCache: true, stale: stale);
        emitted = true;
        if (!stale) return;
      } on Object {
        // A model change makes old entries undecodable: treat as a miss and fetch again.
        await store.delete(key);
      }
    }
    try {
      final json = await fetch();
      final value = decode(json);
      await _writeEntry(key, json);
      yield CacheResult<T>(value, fromCache: false, stale: false);
    } on Object {
      if (!emitted) rethrow;
    }
  }

  /// Reads the saved value without any network. `null` when missing or undecodable.
  Future<T?> peek<T>(String key, T Function(Object? json) decode) async {
    final entry = await _readEntry(key);
    if (entry == null) return null;
    try {
      return decode(entry.data);
    } on Object {
      return null;
    }
  }

  /// Saves [json] under [key] as if it had just been fetched.
  Future<void> put(String key, Object? json) => _writeEntry(key, json);

  /// Removes [key] (after a write that makes it wrong).
  Future<void> invalidate(String key) => store.delete(key);

  /// Removes all keys starting with [prefix].
  Future<void> invalidatePrefix(String prefix) => store.deletePrefix(prefix);

  Future<void> _writeEntry(String key, Object? json) => store.write(key, jsonEncode({'t': _now().millisecondsSinceEpoch, 'd': json}));

  Future<({DateTime savedAt, Object? data})?> _readEntry(String key) async {
    final text = await store.read(key);
    if (text == null) return null;
    try {
      final map = jsonDecode(text);
      if (map is! Map || map['t'] is! int) return null;
      return (savedAt: DateTime.fromMillisecondsSinceEpoch(map['t'] as int), data: map['d']);
    } on FormatException {
      return null;
    }
  }
}

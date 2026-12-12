# Cache (stale-while-revalidate)

1. Implement `KeyValueStore` over your storage:

```dart
class HiveStore implements KeyValueStore {
  HiveStore(this.box);
  final Box<String> box;
  @override Future<String?> read(String key) async => box.get(key);
  @override Future<void> write(String key, String value) => box.put(key, value);
  @override Future<void> delete(String key) => box.delete(key);
  @override Future<void> deletePrefix(String prefix) =>
      box.deleteAll(box.keys.where((k) => k.toString().startsWith(prefix)));
}
```

2. Use it:

```dart
final cache = CachedFetcher(HiveStore(box));
cache.watch<List<Brand>>(
  key: 'app:brands:first',
  maxAge: const Duration(hours: 6),
  fetch: () async => (await api.get(BrandsApi.list)).requireSuccess().data,
  decode: (json) => [for (final m in (json as Map)['brands']) Brand.fromJson(Map.from(m))],
).listen((r) { show(r.value); /* r.fromCache / r.stale tell you what it is */ });
```

Behaviour: saved value first; refresh only if missing or older than `maxAge`; a failed refresh is silent when something is
already shown; an undecodable old entry (model changed) is treated as missing.

Key convention: `<app>:<domain>:...` for shared data and `<app>:<uid>:...` for per-user data, so
`invalidatePrefix('<app>:<uid>:')` clears one user on sign-out. After a write that changes a list, `invalidate` its key.

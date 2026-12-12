import 'package:dio_kit/dio_kit.dart';
import 'package:test/test.dart';

void main() {
  late MemoryKeyValueStore store;
  late DateTime clock;
  late CachedFetcher cache;

  setUp(() {
    store = MemoryKeyValueStore();
    clock = DateTime(2026, 1, 1);
    cache = CachedFetcher(store, now: () => clock);
  });

  Stream<CacheResult<int>> watch(Future<Object?> Function() fetch) =>
      cache.watch<int>(key: 'k', maxAge: const Duration(minutes: 10), fetch: fetch, decode: (j) => j as int);

  test('first call fetches and saves', () async {
    final results = await watch(() async => 1).toList();
    expect(results.map((r) => (r.value, r.fromCache)), [(1, false)]);
    expect(await cache.peek<int>('k', (j) => j as int), 1);
  });

  test('a fresh entry is served without fetching', () async {
    await cache.put('k', 5);
    var fetched = 0;
    final results = await watch(() async {
      fetched++;
      return 6;
    }).toList();
    expect(results.single.value, 5);
    expect(results.single.stale, isFalse);
    expect(fetched, 0);
  });

  test('a stale entry is served, then refreshed', () async {
    await cache.put('k', 5);
    clock = clock.add(const Duration(hours: 1));
    final results = await watch(() async => 6).toList();
    expect(results.map((r) => (r.value, r.fromCache, r.stale)), [(5, true, true), (6, false, false)]);
  });

  test('a failed refresh keeps the cached screen, no error', () async {
    await cache.put('k', 5);
    clock = clock.add(const Duration(hours: 1));
    final results = await watch(() async => throw StateError('offline')).toList();
    expect(results.map((r) => r.value), [5]);
  });

  test('a failed fetch with nothing cached is an error', () async {
    await expectLater(watch(() async => throw StateError('offline')).toList(), throwsStateError);
  });

  test('an undecodable entry counts as a miss', () async {
    await cache.put('k', 'not a number');
    final results = await watch(() async => 9).toList();
    expect(results.single.value, 9);
  });

  test('invalidatePrefix removes one user only', () async {
    await cache.put('w:u1:a', 1);
    await cache.put('w:u2:a', 2);
    await cache.invalidatePrefix('w:u1:');
    expect(await cache.peek<int>('w:u1:a', (j) => j as int), isNull);
    expect(await cache.peek<int>('w:u2:a', (j) => j as int), 2);
  });
}

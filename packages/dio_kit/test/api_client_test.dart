import 'package:dio/dio.dart';
import 'package:dio_kit/dio_kit.dart';
import 'package:test/test.dart';

import 'helpers.dart';

void main() {
  const base = 'https://api.example.test';

  DioApiClient build(FakeAdapter adapter, {TokenProvider? tokens, ApiLogger? logger, ApiLogOptions options = const ApiLogOptions()}) =>
      DioApiClient(ApiConfig(baseUrl: base, tokenProvider: tokens, logger: logger, logOptions: options), adapter: adapter);

  test('unwraps the envelope of a successful answer', () async {
    final adapter = FakeAdapter([FakeAnswer(200, {'data': {'id': 7}, 'error': false})]);
    final response = await build(adapter).get('/v1/things/7');
    expect(response.success, isTrue);
    expect(response.dataMap, {'id': 7});
    expect(response.endpoint, '/v1/things/7');
    expect(response.serverResponse, isNull);
  });

  test('a 422 is returned, not thrown, and keeps the server text', () async {
    final adapter = FakeAdapter([FakeAnswer(422, {'data': {}, 'error': true, 'message': 'city is not allowed'})]);
    final response = await build(adapter).post('/v1/me/sync', data: {'city': 'x'});
    expect(response.success, isFalse);
    expect(response.statusCode, 422);
    expect(response.message, 'city is not allowed');
    expect(response.serverResponse, contains('city is not allowed'));
    expect(() => response.requireSuccess(), throwsA(isA<ApiException>().having((e) => e.kind, 'kind', ApiErrorKind.validation)));
  });

  test('a body that is not JSON does not crash', () async {
    final adapter = FakeAdapter([FakeAnswer(502, '<html>Bad gateway</html>')]);
    final response = await build(adapter).get('/v1/x');
    expect(response.success, isFalse);
    expect(response.serverResponse, contains('Bad gateway'));
    expect(ApiErrorKind.fromStatus(response.statusCode), ApiErrorKind.server);
  });

  test('attaches the token and sends nothing without sign-in', () async {
    final adapter = FakeAdapter([FakeAnswer(200, {'data': 1}), FakeAnswer(200, {'data': 1})]);
    final client = build(adapter, tokens: ({forceRefresh = false}) async => 'T1');
    await client.get('/v1/a');
    await client.get('/v1/b', auth: false);
    expect(adapter.requests[0].headers['Authorization'], 'Bearer T1');
    expect(adapter.requests[1].headers.containsKey('Authorization'), isFalse);
  });

  test('never sends the token to another host', () async {
    final adapter = FakeAdapter([FakeAnswer(200, {'data': 1})]);
    final client = build(adapter, tokens: ({forceRefresh = false}) async => 'T1');
    await client.get('https://other.example.test/x');
    expect(adapter.requests.single.headers.containsKey('Authorization'), isFalse);
  });

  test('a 401 is retried once with a forced token', () async {
    final adapter = FakeAdapter([FakeAnswer(401, {'error': true, 'message': 'expired'}), FakeAnswer(200, {'data': 'ok'})]);
    final forced = <bool>[];
    final client = build(adapter, tokens: ({forceRefresh = false}) async {
      forced.add(forceRefresh);
      return forceRefresh ? 'NEW' : 'OLD';
    });
    final response = await client.get('/v1/a');
    expect(response.success, isTrue);
    expect(forced, [false, true]);
    expect(adapter.requests[0].headers['Authorization'], 'Bearer OLD');
    expect(adapter.requests[1].headers['Authorization'], 'Bearer NEW');
  });

  test('a second 401 is returned, with no third attempt', () async {
    final adapter = FakeAdapter([FakeAnswer(401, {'error': true}), FakeAnswer(401, {'error': true})]);
    final client = build(adapter, tokens: ({forceRefresh = false}) async => 'T');
    final response = await client.get('/v1/a');
    expect(response.statusCode, 401);
    expect(adapter.requests, hasLength(2));
  });

  test('no answer becomes an ApiException with a kind', () async {
    final adapter = FakeAdapter([FakeAnswer(0, null, error: DioExceptionType.connectionError), FakeAnswer(0, null, error: DioExceptionType.receiveTimeout)]);
    final client = build(adapter);
    await expectLater(client.get('/v1/a'), throwsA(isA<ApiException>().having((e) => e.kind, 'kind', ApiErrorKind.offline)));
    await expectLater(client.get('/v1/a'), throwsA(isA<ApiException>().having((e) => e.kind, 'kind', ApiErrorKind.timeout)));
  });

  test('reads Retry-After', () async {
    final adapter = FakeAdapter([FakeAnswer(429, {'error': true}, headers: {'retry-after': ['12']})]);
    final response = await build(adapter).get('/v1/a');
    expect(response.retryAfter, 12);
  });

  test('logs failures with the body and redacts secrets', () async {
    final adapter = FakeAdapter([FakeAnswer(422, {'error': true, 'message': 'bad', 'token': 'SECRET'})]);
    final logger = ListLogger();
    await build(adapter, logger: logger, options: const ApiLogOptions(requestBody: true)).post('/v1/a', data: {'password': 'hunter2', 'x': 1});
    final text = logger.lines.join('\n');
    expect(text, contains('[REDACTED]'));
    expect(text, isNot(contains('hunter2')));
    expect(text, isNot(contains('SECRET')));
    expect(text, contains('bad'));
  });

  test('AppError uses the app text and keeps a technical report', () async {
    final adapter = FakeAdapter([FakeAnswer(404, {'error': true, 'message': 'no such thing'})]);
    final response = await build(adapter).get('/v1/a');
    try {
      response.requireSuccess();
      fail('should throw');
    } on ApiException catch (e) {
      final error = AppError.from(e, messages: (kind, {serverMessage}) => 'LOCAL ${kind.name}');
      expect(error.message, 'LOCAL notFound');
      expect(error.technicalReport(), contains('GET /v1/a -> 404'));
      expect(error.retryable, isFalse);
    }
  });
}

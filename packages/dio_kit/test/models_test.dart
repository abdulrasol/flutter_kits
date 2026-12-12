import 'package:dio_kit/dio_kit.dart';
import 'package:test/test.dart';

void main() {
  group('parsers', () {
    test('DataErrorEnvelopeParser', () {
      const parser = DataErrorEnvelopeParser();
      expect(parser.parse(200, {'data': 5, 'error': false}).data, 5);
      expect(parser.parse(200, {'data': {}, 'error': true, 'message': 'm'}).accepted, isFalse);
      expect(parser.parse(200, [1]).data, [1]);
    });

    test('StatusEnvelopeParser', () {
      const parser = StatusEnvelopeParser();
      expect(parser.parse(200, {'status': false, 'message': 'm'}).accepted, isFalse);
      expect(parser.parse(200, {'status': true, 'data': 3}).data, 3);
    });

    test('RawBodyParser', () {
      expect(const RawBodyParser().parse(200, {'a': 1}).data, {'a': 1});
    });
  });

  group('CursorPage', () {
    test('reads items and cursor', () {
      final page = CursorPage<int>.fromData({'brands': [{'id': 1}, {'id': 2}], 'next_cursor': '2'}, (j) => j['id'] as int, itemsKey: 'brands');
      expect(page.items, [1, 2]);
      expect(page.nextCursor, '2');
      expect(page.hasMore, isTrue);
    });

    test('null cursor is the last page', () {
      final page = CursorPage<int>.fromData({'brands': [], 'next_cursor': null}, (j) => 0, itemsKey: 'brands');
      expect(page.hasMore, isFalse);
    });

    test('a wrong shape fails loudly', () {
      expect(() => CursorPage<int>.fromData({'x': 1}, (j) => 0, itemsKey: 'brands'), throwsFormatException);
      expect(() => CursorPage<int>.fromData('text', (j) => 0, itemsKey: 'brands'), throwsFormatException);
    });

    test('pageQuery leaves out nulls', () {
      expect(pageQuery(limit: 20), {'limit': 20});
      expect(pageQuery(cursor: '5', extra: {'q': 'a', 'x': null}), {'cursor': '5', 'q': 'a'});
    });
  });

  group('ApiErrorKind', () {
    test('maps statuses', () {
      expect(ApiErrorKind.fromStatus(401), ApiErrorKind.unauthorized);
      expect(ApiErrorKind.fromStatus(422), ApiErrorKind.validation);
      expect(ApiErrorKind.fromStatus(429), ApiErrorKind.rateLimited);
      expect(ApiErrorKind.fromStatus(503), ApiErrorKind.server);
      expect(ApiErrorKind.server.retryable, isTrue);
      expect(ApiErrorKind.validation.retryable, isFalse);
    });
  });

  group('PrintApiLogger', () {
    test('cuts long lines and stays silent when disabled', () {
      final out = <String>[];
      PrintApiLogger(enabled: true, chunkSize: 10, sink: out.add).log('a' * 25);
      expect(out.map((e) => e.length), [10, 10, 5]);
      final silent = <String>[];
      PrintApiLogger(enabled: false, sink: silent.add).log('x');
      expect(silent, isEmpty);
    });
  });
}

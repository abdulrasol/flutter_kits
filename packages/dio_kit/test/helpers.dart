import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:dio_kit/dio_kit.dart';

/// One scripted answer.
class FakeAnswer {
  FakeAnswer(this.status, this.body, {this.headers = const {}, this.error});

  final int status;
  final Object? body;
  final Map<String, List<String>> headers;
  final DioExceptionType? error;
}

/// A [HttpClientAdapter] that answers from a queue and records every request.
class FakeAdapter implements HttpClientAdapter {
  FakeAdapter(this.answers);

  final List<FakeAnswer> answers;
  final List<RequestOptions> requests = [];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requests.add(options);
    final answer = answers.removeAt(0);
    if (answer.error != null) throw DioException(requestOptions: options, type: answer.error!, message: 'fake ${answer.error}');
    final text = answer.body is String ? answer.body as String : jsonEncode(answer.body);
    return ResponseBody.fromString(text, answer.status, headers: {
      Headers.contentTypeHeader: ['application/json'],
      ...answer.headers,
    });
  }

  @override
  void close({bool force = false}) {}
}

/// Collects log lines.
class ListLogger implements ApiLogger {
  final List<String> lines = [];

  @override
  void log(String message) => lines.add(message);
}

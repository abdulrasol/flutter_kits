import 'dart:convert';

import 'package:dio/dio.dart';

import '../logging/api_logger.dart';

/// Writes one readable block per call to an [ApiLogger]. Secrets are redacted.
class ApiLogInterceptor extends Interceptor {
  /// Creates the interceptor.
  ApiLogInterceptor(this.logger, this.logOptions);

  /// Destination.
  final ApiLogger logger;

  /// What to log.
  final ApiLogOptions logOptions;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    if (logOptions.endpoint) logger.log('[API] ${options.method} -> ${options.uri}');
    if (logOptions.requestBody && options.data != null) logger.log('[API] request: ${_pretty(options.data)}');
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    final status = response.statusCode;
    final failed = status == null || status < 200 || status >= 300;
    if (logOptions.response || failed) logger.log('[API] ${response.requestOptions.method} ${response.requestOptions.path} <- $status');
    if (failed || logOptions.responseBody) logger.log('[API] response: ${_pretty(response.data)}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    logger.log('[API] ${err.requestOptions.method} ${err.requestOptions.path} !! ${err.type.name}: ${err.message ?? err.error}');
    handler.next(err);
  }

  String _pretty(Object? data) {
    Object? value = data;
    if (value is String) {
      try {
        value = jsonDecode(value);
      } on FormatException {
        return value as String;
      }
    }
    try {
      return jsonEncode(redact(value));
    } on Object {
      return '$value';
    }
  }
}

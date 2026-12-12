import 'dart:convert';

import 'package:dio/dio.dart';

import '../errors/api_error_kind.dart';
import '../errors/api_exception.dart';
import '../interceptors/auth_interceptor.dart';
import '../interceptors/log_interceptor.dart';
import '../models/api_response.dart';
import 'api_client.dart';
import 'api_config.dart';

/// [ApiClient] on top of Dio.
///
/// WHY responses are read as text and decoded here: a proxy or a crashed server may answer with an HTML or plain
/// text body; decoding ourselves means such an answer becomes an [ApiResponse] with `serverResponse`
/// instead of a Dio parsing exception.
class DioApiClient extends ApiClient {
  /// Creates the client. Pass [dio] to reuse one, or [adapter] (for tests) to replace the network.
  DioApiClient(this.config, {Dio? dio, HttpClientAdapter? adapter}) : dio = dio ?? Dio() {
    this.dio.options
      ..baseUrl = config.baseUrl
      ..connectTimeout = config.connectTimeout
      ..receiveTimeout = config.receiveTimeout
      ..responseType = ResponseType.plain
      // WHY accept every status: the caller reads the server's explanation of a 4xx/5xx from the ApiResponse.
      ..validateStatus = ((_) => true)
      ..headers.addAll({'Accept': 'application/json', ...config.defaultHeaders});
    if (adapter != null) this.dio.httpClientAdapter = adapter;
    final tokenProvider = config.tokenProvider;
    if (tokenProvider != null) {
      this.dio.interceptors.add(AuthInterceptor(dio: this.dio, baseUrl: config.baseUrl, tokenProvider: tokenProvider));
    }
    final logger = config.logger;
    if (logger != null) this.dio.interceptors.add(ApiLogInterceptor(logger, config.logOptions));
  }

  /// The settings this client was built with.
  final ApiConfig config;

  /// The underlying Dio (exposed for advanced use such as downloads).
  final Dio dio;

  @override
  Future<ApiResponse> request(
    String method,
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool auth = true,
    CancelToken? cancelToken,
  }) async {
    final extra = await config.headersProvider?.call() ?? const <String, String>{};
    try {
      final response = await dio.request<dynamic>(
        path,
        data: data,
        queryParameters: query,
        cancelToken: cancelToken,
        options: Options(method: method, headers: {...extra, ...?headers}, extra: {ApiExtras.skipAuth: !auth}),
      );
      return ApiResponse.fromHttp(
        statusCode: response.statusCode,
        body: _decode(response.data),
        parser: config.parser,
        endpoint: _endpoint(response.requestOptions),
        method: method,
        retryAfter: int.tryParse(response.headers.value('retry-after') ?? ''),
        headers: {for (final entry in response.headers.map.entries) entry.key: entry.value.join(', ')},
      );
    } on DioException catch (error) {
      throw _transportError(error, method);
    }
  }

  static Object? _decode(Object? raw) {
    if (raw is! String) return raw;
    final text = raw.trim();
    if (text.isEmpty) return null;
    try {
      return jsonDecode(text);
    } on FormatException {
      return raw;
    }
  }

  static String _endpoint(RequestOptions options) {
    final uri = options.uri;
    return uri.hasQuery ? '${uri.path}?${uri.query}' : uri.path;
  }

  static ApiException _transportError(DioException error, String method) {
    final kind = switch (error.type) {
      DioExceptionType.connectionTimeout || DioExceptionType.sendTimeout || DioExceptionType.receiveTimeout => ApiErrorKind.timeout,
      DioExceptionType.connectionError => ApiErrorKind.offline,
      DioExceptionType.cancel => ApiErrorKind.cancelled,
      _ => ApiErrorKind.unknown,
    };
    return ApiException.transport(
      kind: kind,
      message: error.message ?? error.type.name,
      cause: error.error,
      endpoint: _endpoint(error.requestOptions),
      method: method,
    );
  }
}

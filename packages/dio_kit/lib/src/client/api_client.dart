import 'package:dio/dio.dart';

import '../models/api_response.dart';

/// The only thing repositories depend on. Swap [DioApiClient] for a fake in tests.
///
/// Contract: any HTTP answer (2xx, 4xx, 5xx) is returned as an [ApiResponse]; only "no answer"
/// (offline, timeout, cancelled) throws an `ApiException`.
abstract class ApiClient {
  /// Sends one request. [path] is relative to the base URL (or an absolute URL, which gets NO token
  /// unless it is on the base host). [auth] `false` marks a public route.
  Future<ApiResponse> request(
    String method,
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool auth = true,
    CancelToken? cancelToken,
  });

  /// GET.
  Future<ApiResponse> get(String path, {Map<String, dynamic>? query, Map<String, String>? headers, bool auth = true, CancelToken? cancelToken}) =>
      request('GET', path, query: query, headers: headers, auth: auth, cancelToken: cancelToken);

  /// POST.
  Future<ApiResponse> post(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool auth = true,
    CancelToken? cancelToken,
  }) => request('POST', path, data: data, query: query, headers: headers, auth: auth, cancelToken: cancelToken);

  /// PUT.
  Future<ApiResponse> put(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool auth = true,
    CancelToken? cancelToken,
  }) => request('PUT', path, data: data, query: query, headers: headers, auth: auth, cancelToken: cancelToken);

  /// PATCH.
  Future<ApiResponse> patch(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool auth = true,
    CancelToken? cancelToken,
  }) => request('PATCH', path, data: data, query: query, headers: headers, auth: auth, cancelToken: cancelToken);

  /// DELETE.
  Future<ApiResponse> delete(
    String path, {
    Object? data,
    Map<String, dynamic>? query,
    Map<String, String>? headers,
    bool auth = true,
    CancelToken? cancelToken,
  }) => request('DELETE', path, data: data, query: query, headers: headers, auth: auth, cancelToken: cancelToken);
}

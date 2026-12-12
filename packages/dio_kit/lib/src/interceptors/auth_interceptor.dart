import 'package:dio/dio.dart';

import '../client/api_config.dart';

/// Request option keys used between the client and this interceptor.
abstract final class ApiExtras {
  /// `true` on a public route: no token is attached.
  static const String skipAuth = 'dio_kit_skip_auth';

  /// Set by the interceptor on the single retry after a 401.
  static const String retried = 'dio_kit_retried';
}

/// Attaches `Authorization: Bearer <token>` and repeats a request ONCE with a freshly forced token after a 401.
///
/// Security: the token is attached only when the request goes to the same scheme, host and port as
/// the base URL, so a call to a third party (a maps API, a CDN) can never leak it.
class AuthInterceptor extends Interceptor {
  /// Creates the interceptor. [dio] is used for the retry.
  AuthInterceptor({required Dio dio, required String baseUrl, required TokenProvider tokenProvider})
    : _dio = dio,
      _base = Uri.parse(baseUrl),
      _tokenProvider = tokenProvider;

  final Dio _dio;
  final Uri _base;
  final TokenProvider _tokenProvider;

  bool _isOurHost(Uri uri) => uri.scheme == _base.scheme && uri.host == _base.host && uri.port == _base.port;

  bool _wantsToken(RequestOptions options) => options.extra[ApiExtras.skipAuth] != true && _isOurHost(options.uri);

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    if (_wantsToken(options)) {
      final token = await _tokenProvider(forceRefresh: options.extra[ApiExtras.retried] == true);
      if (token != null && token.isNotEmpty) options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  Future<void> onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) async {
    final options = response.requestOptions;
    final canRetry = response.statusCode == 401 && options.headers.containsKey('Authorization') && options.extra[ApiExtras.retried] != true;
    if (!canRetry) return handler.next(response);
    try {
      // WHY one retry: an ID token that expired between "get token" and "server checks it" is the common 401.
      // A second 401 means the session is really gone, which the caller must handle (sign out).
      final retried = await _dio.fetch<dynamic>(options.copyWith(extra: {...options.extra, ApiExtras.retried: true}));
      handler.resolve(retried);
    } on DioException catch (error) {
      handler.reject(error);
    }
  }
}

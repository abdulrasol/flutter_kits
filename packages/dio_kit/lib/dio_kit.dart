/// A reusable Dio based API client: authentication with one retry, configurable
/// response envelopes, cursor paging, error classification, redacted logging and
/// a small stale-while-revalidate cache. Pure Dart, no app or backend specifics.
library;

export 'package:dio/dio.dart' show CancelToken;
export 'src/cache/cached_fetcher.dart';
export 'src/cache/key_value_store.dart';
export 'src/client/api_client.dart';
export 'src/client/api_config.dart';
export 'src/client/dio_api_client.dart';
export 'src/errors/api_error_kind.dart';
export 'src/errors/api_exception.dart';
export 'src/errors/app_error.dart';
export 'src/interceptors/auth_interceptor.dart';
export 'src/logging/api_logger.dart';
export 'src/models/api_response.dart';
export 'src/models/cursor_page.dart';
export 'src/models/response_parser.dart';

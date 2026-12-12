import '../logging/api_logger.dart';
import '../models/response_parser.dart';

/// Returns the current access token. With `forceRefresh: true` it must skip any cache and fetch a new one.
/// Return `null` when nobody is signed in (the request then goes out without a token).
///
/// Example for Firebase Auth: `({forceRefresh = false}) async => FirebaseAuth.instance.currentUser?.getIdToken(forceRefresh)`.
typedef TokenProvider = Future<String?> Function({bool forceRefresh});

/// Returns headers added to every request (language, app version...). Called per request, so it can read live state.
typedef HeadersProvider = Future<Map<String, String>> Function();

/// Everything a [DioApiClient] needs to know. Nothing here is specific to one backend.
class ApiConfig {
  /// Creates a configuration.
  const ApiConfig({
    required this.baseUrl,
    this.parser = const DataErrorEnvelopeParser(),
    this.tokenProvider,
    this.headersProvider,
    this.defaultHeaders = const {},
    this.connectTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 30),
    this.logger,
    this.logOptions = const ApiLogOptions(),
  });

  /// Root of the API, for example `https://api.example.com`. The token is sent ONLY to this host.
  final String baseUrl;

  /// How this backend wraps its answers.
  final ResponseParser parser;

  /// Source of the bearer token. `null` = the app has no sign-in.
  final TokenProvider? tokenProvider;

  /// Extra per-request headers, for example `Accept-Language`.
  final HeadersProvider? headersProvider;

  /// Fixed headers.
  final Map<String, String> defaultHeaders;

  /// Time to open the connection.
  final Duration connectTimeout;

  /// Time to receive the answer.
  final Duration receiveTimeout;

  /// Log destination. `null` = no logging.
  final ApiLogger? logger;

  /// What to log.
  final ApiLogOptions logOptions;
}

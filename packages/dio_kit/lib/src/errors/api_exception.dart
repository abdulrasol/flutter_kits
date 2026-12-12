import '../models/api_response.dart';
import 'api_error_kind.dart';

/// Thrown when a call produced no usable result: either no answer at all (offline, timeout)
/// or [ApiResponse.requireSuccess] was asked to turn a failed answer into an error.
class ApiException implements Exception {
  /// Wraps a failed [response]. Prefer [ApiResponse.requireSuccess].
  ApiException(ApiResponse response, {String? fallbackMessage})
    : response = response,
      kind = ApiErrorKind.fromStatus(response.statusCode),
      message = response.message ?? fallbackMessage ?? 'Request failed (${response.statusCode})',
      cause = null,
      endpoint = response.endpoint,
      method = response.method;

  /// A failure with no HTTP answer (offline, timeout, cancelled).
  const ApiException.transport({required this.kind, required this.message, this.cause, this.endpoint, this.method}) : response = null;

  /// The failed answer, or `null` when the server never answered.
  final ApiResponse? response;

  /// What kind of failure this is.
  final ApiErrorKind kind;

  /// A developer facing text. Show users an app supplied localized text instead (see `AppError`).
  final String message;

  /// The underlying error, if any.
  final Object? cause;

  /// Path of the request, if known.
  final String? endpoint;

  /// HTTP method of the request, if known.
  final String? method;

  /// HTTP status, or `null` without an answer.
  int? get statusCode => response?.statusCode;

  /// Multi-line text for logs and "copy error" buttons: what was called, what came back.
  String technicalReport() {
    final lines = <String>[
      '${method ?? '?'} ${endpoint ?? '?'} -> ${statusCode ?? 'no answer'} ($kind)',
      'message: $message',
      if (response?.errorCode != null) 'code: ${response!.errorCode}',
      if (response?.serverResponse != null) 'server: ${response!.serverResponse}',
      if (cause != null) 'cause: $cause',
    ];
    return lines.join('\n');
  }

  @override
  String toString() => 'ApiException($kind, status: $statusCode, $message)';
}

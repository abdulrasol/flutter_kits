import 'api_error_kind.dart';
import 'api_exception.dart';

/// Builds the text a USER sees for a failure. The app supplies it from its own localization
/// (so this package carries no language), for example `(kind, {serverMessage}) => l10n.errorFor(kind)`.
typedef ErrorMessageBuilder = String Function(ApiErrorKind kind, {String? serverMessage});

/// An error ready for a screen: a localized [message] for the user and a [technical] report for developers.
class AppError {
  /// Creates an error from its parts.
  const AppError({required this.kind, required this.message, required this.technical, this.statusCode, this.retryAfter});

  /// Converts anything thrown by a call into an [AppError].
  factory AppError.from(Object error, {required ErrorMessageBuilder messages}) {
    if (error is ApiException) {
      return AppError(
        kind: error.kind,
        message: messages(error.kind, serverMessage: error.response?.message),
        technical: error.technicalReport(),
        statusCode: error.statusCode,
        retryAfter: error.response?.retryAfter,
      );
    }
    // WHY: a model parser that rejects a changed server shape throws FormatException.
    final kind = error is FormatException ? ApiErrorKind.badResponse : ApiErrorKind.unknown;
    return AppError(kind: kind, message: messages(kind), technical: '${error.runtimeType}: $error');
  }

  /// What went wrong, as a category.
  final ApiErrorKind kind;

  /// Localized text for the user.
  final String message;

  /// Text for developers: what was called and what came back.
  final String technical;

  /// HTTP status, if there was an answer.
  final int? statusCode;

  /// Seconds the server asked to wait before retrying, if it said so.
  final int? retryAfter;

  /// Whether a "try again" button makes sense.
  bool get retryable => kind.retryable;

  /// The text for a "copy error details" action.
  String technicalReport() => technical;

  @override
  String toString() => 'AppError($kind, $message)';
}

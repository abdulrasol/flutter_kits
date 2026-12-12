/// What a [ResponseParser] reads out of a decoded response body.
class ParsedBody {
  /// Creates the result of parsing one body.
  const ParsedBody({this.data, this.message, this.errorCode, this.accepted = true});

  /// The payload the app works with (the unwrapped `data` of an envelope, or the body itself).
  final Object? data;

  /// The server's own message, if the body carries one.
  final String? message;

  /// A machine readable reason (for example `TOKEN_INVALID`), if the body carries one.
  final String? errorCode;

  /// `false` when the body itself says the call failed even though the HTTP status was 2xx.
  final bool accepted;
}

/// Turns a decoded body into a [ParsedBody]. One implementation per backend envelope style.
///
/// WHY: every backend wraps answers differently (`{data, error}`, `{status, data}`, nothing at all).
/// Everything else in the package is envelope-agnostic and asks the parser.
abstract interface class ResponseParser {
  /// Reads [body] (already JSON-decoded when it was JSON, otherwise the raw text or `null`).
  ParsedBody parse(int? statusCode, Object? body);
}

String? _text(Object? value) {
  final text = value?.toString().trim();
  return text == null || text.isEmpty ? null : text;
}

/// `{ "data": ..., "error": false }` and, on failure, `{ "data": {}, "error": true, "message": "..." }`.
class DataErrorEnvelopeParser implements ResponseParser {
  /// Creates the parser. The key names can be changed for a similar envelope.
  const DataErrorEnvelopeParser({this.dataKey = 'data', this.errorKey = 'error', this.messageKey = 'message', this.codeKey = 'error_code'});

  /// Key of the payload.
  final String dataKey;

  /// Key of the boolean that is `true` on failure.
  final String errorKey;

  /// Key of the server message.
  final String messageKey;

  /// Key of the machine readable error code.
  final String codeKey;

  @override
  ParsedBody parse(int? statusCode, Object? body) {
    if (body is! Map) return ParsedBody(data: body);
    return ParsedBody(
      data: body[dataKey],
      message: _text(body[messageKey]),
      errorCode: _text(body[codeKey]),
      accepted: body[errorKey] != true,
    );
  }
}

/// `{ "status": true, "data": ..., "message": "..." }`. A `status` of `false` (or `"error"`/`"fail"`) means failure.
class StatusEnvelopeParser implements ResponseParser {
  /// Creates the parser. The key names can be changed for a similar envelope.
  const StatusEnvelopeParser({this.statusKey = 'status', this.dataKey = 'data', this.messageKey = 'message', this.codeKey = 'error_code'});

  /// Key of the success flag.
  final String statusKey;

  /// Key of the payload.
  final String dataKey;

  /// Key of the server message.
  final String messageKey;

  /// Key of the machine readable error code.
  final String codeKey;

  @override
  ParsedBody parse(int? statusCode, Object? body) {
    if (body is! Map) return ParsedBody(data: body);
    final status = body[statusKey];
    final failed = status == false || status == 'error' || status == 'fail';
    return ParsedBody(
      data: body.containsKey(dataKey) ? body[dataKey] : body,
      message: _text(body[messageKey]),
      errorCode: _text(body[codeKey]),
      accepted: !failed,
    );
  }
}

/// No envelope: the body is the payload. Only a `message` key is read, if the body is a map.
class RawBodyParser implements ResponseParser {
  /// Creates the parser.
  const RawBodyParser({this.messageKey = 'message'});

  /// Key of the server message.
  final String messageKey;

  @override
  ParsedBody parse(int? statusCode, Object? body) => ParsedBody(data: body, message: body is Map ? _text(body[messageKey]) : null);
}

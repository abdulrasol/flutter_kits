import 'dart:convert';

import '../errors/api_exception.dart';
import 'response_parser.dart';

/// What every call of an [ApiClient] returns for ANY HTTP answer (2xx or not). Only "no answer at all"
/// (offline, timeout) throws, so a screen can read the server's explanation of a 4xx/5xx.
class ApiResponse {
  /// Creates a response. Normally built by [ApiResponse.fromHttp].
  const ApiResponse({
    required this.statusCode,
    required this.success,
    this.body,
    this.data,
    this.message,
    this.errorCode,
    this.endpoint,
    this.method,
    this.retryAfter,
    this.serverResponse,
    this.headers = const {},
  });

  /// Longest server answer kept in [serverResponse]. It only feeds error reports and logs.
  static const int maxServerResponseLength = 2000;

  /// Builds a response from the parts of an HTTP answer, using [parser] to read the envelope.
  /// `success` means a 2xx status AND a body the parser accepts.
  factory ApiResponse.fromHttp({
    required int? statusCode,
    required Object? body,
    required ResponseParser parser,
    String? endpoint,
    String? method,
    int? retryAfter,
    Map<String, String> headers = const {},
  }) {
    final parsed = parser.parse(statusCode, body);
    final success = statusCode != null && statusCode >= 200 && statusCode < 300 && parsed.accepted;
    return ApiResponse(
      statusCode: statusCode,
      success: success,
      body: body,
      data: parsed.data,
      message: parsed.message,
      errorCode: parsed.errorCode,
      endpoint: endpoint,
      method: method,
      retryAfter: retryAfter,
      // WHY failures only: a failed answer is what a developer needs (a 422 lists the rejected fields);
      // keeping every successful body as text would double the memory of big lists.
      serverResponse: success ? null : _describe(body),
      headers: headers,
    );
  }

  /// HTTP status, or `null` if there was none.
  final int? statusCode;

  /// 2xx and accepted by the parser.
  final bool success;

  /// The decoded body exactly as received (map, list, text or bytes).
  final Object? body;

  /// The payload after the parser removed the envelope.
  final Object? data;

  /// The server's own message, if any (often a developer text, not for end users).
  final String? message;

  /// The server's machine readable reason, if any.
  final String? errorCode;

  /// Path (with query, without host) of the request. For error reports.
  final String? endpoint;

  /// HTTP method of the request. For error reports.
  final String? method;

  /// Seconds the server asked the client to wait (`Retry-After`), if it sent the header.
  final int? retryAfter;

  /// The raw answer of a FAILED request, shortened. `null` for successful answers.
  final String? serverResponse;

  /// Response headers, one text per name (repeated values joined with a comma).
  final Map<String, String> headers;

  /// [data] as a map, or `null` if it is not one.
  Map<String, dynamic>? get dataMap => data is Map ? Map<String, dynamic>.from(data as Map) : null;

  /// [data] as a list, or `null` if it is not one.
  List<dynamic>? get dataList => data is List ? List<dynamic>.from(data as List) : null;

  /// Returns `this` when [success], otherwise throws an [ApiException] carrying the whole response.
  ApiResponse requireSuccess({String? fallbackMessage}) {
    if (success) return this;
    throw ApiException(this, fallbackMessage: fallbackMessage);
  }

  static String? _describe(Object? body) {
    if (body == null) return null;
    String text;
    try {
      text = body is String ? body : jsonEncode(body);
    } on Object {
      // A body that cannot be encoded (bytes, odd objects) must never break error handling.
      text = body.toString();
    }
    text = text.trim();
    if (text.isEmpty) return null;
    return text.length > maxServerResponseLength ? '${text.substring(0, maxServerResponseLength)}…' : text;
  }

  @override
  String toString() => 'ApiResponse(status: $statusCode, success: $success, message: $message, errorCode: $errorCode, data: $data)';
}

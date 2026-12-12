/// The few kinds of failure an app screen needs to tell apart. Everything else is [unknown].
enum ApiErrorKind {
  /// No connection (DNS, refused, offline).
  offline,

  /// The server did not answer in time.
  timeout,

  /// The caller cancelled the request.
  cancelled,

  /// 401: the session is missing or expired.
  unauthorized,

  /// 403: signed in but not allowed.
  forbidden,

  /// 404: the thing does not exist.
  notFound,

  /// 409: the request clashes with the current state.
  conflict,

  /// 400/422: the server rejected what was sent.
  validation,

  /// 429: too many requests.
  rateLimited,

  /// 5xx.
  server,

  /// An answer arrived but its shape or envelope was not what the app expects.
  badResponse,

  /// Anything else.
  unknown;

  /// Maps an HTTP status to a kind. A 2xx maps to [badResponse] because it is only asked about
  /// when the envelope refused an otherwise successful answer.
  static ApiErrorKind fromStatus(int? status) {
    if (status == null) return unknown;
    if (status >= 200 && status < 300) return badResponse;
    if (status >= 500) return server;
    return switch (status) {
      401 => unauthorized,
      403 => forbidden,
      404 => notFound,
      409 => conflict,
      400 || 422 => validation,
      429 => rateLimited,
      _ => unknown,
    };
  }

  /// Whether trying the same request again later can plausibly succeed.
  bool get retryable => this == offline || this == timeout || this == server || this == rateLimited;
}

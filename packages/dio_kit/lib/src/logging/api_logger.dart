/// Where log lines go. Implement it to forward to an app logger.
abstract interface class ApiLogger {
  /// Receives one finished line (may contain line breaks).
  void log(String message);
}

/// Which parts of a call are logged. Failed answers always log their body: that is what a developer needs.
class ApiLogOptions {
  /// Creates the options.
  const ApiLogOptions({this.endpoint = true, this.response = true, this.requestBody = false, this.responseBody = false});

  /// Everything off.
  static const ApiLogOptions none = ApiLogOptions(endpoint: false, response: false);

  /// Log "METHOD url" before sending.
  final bool endpoint;

  /// Log the status line after the answer.
  final bool response;

  /// Log the (redacted) request body.
  final bool requestBody;

  /// Log the (redacted) response body of successful answers.
  final bool responseBody;
}

/// Prints through a `print`-like function, in chunks, only when [enabled].
///
/// WHY chunks: consoles cut long lines (about 1000 characters on Android), so a big JSON answer would be
/// truncated silently. WHY [enabled]: the package is pure Dart and cannot know about `kDebugMode`;
/// pass it from the app, so release builds print nothing.
class PrintApiLogger implements ApiLogger {
  /// Creates the logger. [sink] defaults to `print`.
  PrintApiLogger({required this.enabled, this.chunkSize = 800, void Function(String)? sink}) : _sink = sink ?? _defaultSink;

  /// Whether anything is printed.
  final bool enabled;

  /// Longest piece printed at once.
  final int chunkSize;

  final void Function(String) _sink;

  static void _defaultSink(String line) {
    // ignore: avoid_print
    print(line);
  }

  @override
  void log(String message) {
    if (!enabled) return;
    for (final line in message.split('\n')) {
      if (line.length <= chunkSize) {
        _sink(line);
        continue;
      }
      for (var i = 0; i < line.length; i += chunkSize) {
        _sink(line.substring(i, i + chunkSize > line.length ? line.length : i + chunkSize));
      }
    }
  }
}

/// Replaces the values of secret-looking keys, at any depth, so tokens and passwords never reach a log.
Object? redact(Object? value, {Set<String> keys = defaultRedactedKeys}) {
  if (value is Map) {
    return {
      for (final entry in value.entries)
        entry.key: keys.contains(entry.key.toString().toLowerCase()) ? '[REDACTED]' : redact(entry.value, keys: keys),
    };
  }
  if (value is List) return [for (final item in value) redact(item, keys: keys)];
  return value;
}

/// Keys whose values are hidden by [redact] (compared in lower case).
const Set<String> defaultRedactedKeys = {
  'password',
  'new_password',
  'current_password',
  'token',
  'access_token',
  'refresh_token',
  'id_token',
  'authorization',
  'secret',
  'api_key',
  'otp',
  'code_verifier',
};

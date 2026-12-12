# Errors

Two layers, on purpose:

1. **`ApiResponse`** — every HTTP answer. A 422 from the server is data (it says which field is wrong), not an exception.
2. **`ApiException`** — thrown for "no answer" (`offline`, `timeout`, `cancelled`) and by `requireSuccess()`.

`ApiErrorKind` has twelve values: `offline, timeout, cancelled, unauthorized, forbidden, notFound, conflict,
validation, rateLimited, server, badResponse, unknown`. `kind.retryable` is true for offline, timeout, server, rateLimited.

`AppError.from(error, messages: ...)` gives `message` (YOUR localized text) and `technicalReport()`:

```
GET /v1/brands?limit=20 -> 502 (ApiErrorKind.server)
message: Request failed (502)
server: <html>Bad gateway</html>
```

`FormatException` (thrown by `CursorPage.fromData` when the server shape changed) becomes `badResponse`.

401 handling: the client already retried once with a fresh token. If you still see `unauthorized`, the session is
gone: sign the user out.

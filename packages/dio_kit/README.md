# dio_kit

A small, reusable **Dio based API client** for any REST backend. Pure Dart (no Flutter, no `dart:io`),
one dependency (`dio`). Nothing in it knows about a particular app or server.

> العربية: مكتبة عامة لاستدعاء أي REST API: توكن مع إعادة محاولة واحدة عند 401، فك غلاف الرد، ترقيم بالمؤشر،
> تصنيف الأخطاء مع نص محلي من التطبيق، سجل مُخفّى الأسرار، وكاش صغير (يعرض المحفوظ ثم يحدّث). الدليل في `doc/`.

## What you get

| Piece | What it solves |
|---|---|
| `DioApiClient` / `ApiClient` | One call returns an `ApiResponse` for **any** HTTP answer; only "no answer" throws. |
| `ResponseParser` | Each backend wraps answers differently. Pick `DataErrorEnvelopeParser`, `StatusEnvelopeParser`, `RawBodyParser`, or write 10 lines. |
| `TokenProvider` + `AuthInterceptor` | Async token, **one** retry with a forced refresh after 401, token sent **only** to your host. |
| `ApiErrorKind`, `ApiException`, `AppError` | Few categories; the user text comes from YOUR localization; a technical report for developers. |
| `ApiLogger`, `PrintApiLogger`, `redact` | Readable per-call log, chunked, debug-only, passwords/tokens hidden. |
| `CursorPage`, `pageQuery` | Cursor paging (`items` + `next_cursor`). |
| `CachedFetcher`, `KeyValueStore` | Stale-while-revalidate over any storage you plug in. |

## Install (path dependency)

```yaml
dependencies:
  dio_kit:
    path: ../dio_kit   # adjust to where you keep it
```

## 60-second use

```dart
final api = DioApiClient(ApiConfig(
  baseUrl: 'https://api.example.com',
  tokenProvider: ({forceRefresh = false}) async => currentToken(forceRefresh),
  logger: PrintApiLogger(enabled: kDebugMode),
));

final response = await api.get('/v1/brands', query: pageQuery(limit: 20));
if (response.success) { /* response.data */ } else { /* response.statusCode, response.message */ }
// or: response.requireSuccess() throws ApiException
```

Full wiring: `example/example.dart`. Guides: `doc/`.

## Rules of the package

1. **Routes are not in this package.** Keep one `abstract final class XxxApi` per domain in your app (see `doc/ROUTES.md`).
2. **No user-facing text here.** You pass an `ErrorMessageBuilder` that returns your localized strings.
3. **No storage here.** You implement `KeyValueStore` (a 4 method class) over Hive/SharedPreferences.
4. **Token only to the base host.** Absolute URLs to other hosts never get `Authorization`.

## Verify

```bash
dart pub get && dart analyze && dart test
```

# Getting started

## 1. Build one client (in your DI)

```dart
final client = DioApiClient(ApiConfig(
  baseUrl: Env.apiBaseUrl,
  parser: const DataErrorEnvelopeParser(),
  tokenProvider: ({forceRefresh = false}) async =>
      FirebaseAuth.instance.currentUser?.getIdToken(forceRefresh),
  headersProvider: () async => {'Accept-Language': currentLanguageCode()},
  logger: PrintApiLogger(enabled: kDebugMode),
));
getIt.registerSingleton<ApiClient>(client);
```

Repositories receive `ApiClient` (the abstract class) and never see Dio.

## 2. Make calls

```dart
final r = await api.get(BrandsApi.list, query: pageQuery(limit: 20, cursor: cursor));
final data = r.requireSuccess().data;           // throws ApiException on 4xx/5xx
```

* `get/post/put/patch/delete` return an `ApiResponse` for every HTTP answer.
* They **throw** `ApiException` only when there was no answer (`offline`, `timeout`, `cancelled`).
* `auth: false` marks a public route (no token).
* Pass a `CancelToken` to cancel (for search-as-you-type).

## 3. Choose the envelope

| Backend answers | Parser |
|---|---|
| `{"data":..., "error":false, "message":...}` | `DataErrorEnvelopeParser` |
| `{"status":true, "data":..., "message":...}` | `StatusEnvelopeParser` |
| the payload itself | `RawBodyParser` |
| anything else | implement `ResponseParser.parse` |

## 4. Show errors

```dart
try { ... } catch (e) {
  final err = AppError.from(e, messages: (kind, {serverMessage}) => switch (kind) {
    ApiErrorKind.offline => l10n.errorOffline,
    ApiErrorKind.unauthorized => l10n.errorSessionExpired,
    _ => l10n.errorGeneric,
  });
  showSnack(err.message);          // for the user
  debugPrint(err.technicalReport()); // for the developer / "copy details" button
}
```

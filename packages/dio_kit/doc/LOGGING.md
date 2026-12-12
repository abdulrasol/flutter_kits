# Logging

```dart
ApiConfig(logger: PrintApiLogger(enabled: kDebugMode), logOptions: const ApiLogOptions(requestBody: true))
```

Output:

```
[API] POST -> https://api.example.com/v1/me/sync
[API] request: {"city":"x","password":"[REDACTED]"}
[API] POST /v1/me/sync <- 422
[API] response: {"data":{},"error":true,"message":"city is not allowed"}
```

* Failed answers (non-2xx) always print their body; successful bodies only with `responseBody: true`.
* Long lines are cut in `chunkSize` (default 800) pieces so consoles do not truncate them.
* `redact` hides `password, token, authorization, ...` at any depth (`defaultRedactedKeys`).
* To forward to your own logger implement `ApiLogger.log`.

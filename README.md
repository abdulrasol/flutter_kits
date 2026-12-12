# flutter_kits

Shared Dart / Flutter libraries used across apps. Each package lives in `packages/` and can be used as a git dependency.

| Package | What it is |
| :-- | :-- |
| [`geo_kit`](packages/geo_kit) | Countries, ISO codes, names, flags, dial codes, currencies and Iraqi provinces. Pure Dart. |
| [`dio_kit`](packages/dio_kit) | Dio-based API client: token handling, response envelopes, cursor paging, error classification, redacted logging, small cache. Pure Dart + Dio. |

## Use

```yaml
dependencies:
  geo_kit:
    git:
      url: https://github.com/abdulrasol/flutter_kits.git
      path: packages/geo_kit
      ref: v0.1.0
  dio_kit:
    git:
      url: https://github.com/abdulrasol/flutter_kits.git
      path: packages/dio_kit
      ref: v0.1.0
```

New shared packages (UI widgets, etc.) are added as new folders under `packages/`.
